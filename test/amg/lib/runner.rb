require "yaml"
require "digest"

module AMG
  SCENARIOS_PATH = Rails.root.join("test/amg/scenarios.yml")
  RAW_DIR = Rails.root.join("test/amg/results/raw")

  # Runs scenarios against the REAL agent — real LLM (OpenRouter), real in-process
  # tools, real seeded DB — and emits raw, comparable output. It does NOT judge:
  # pass/fail is the skill's job (Claude reads this output against reference_data.md
  # and writes the diagnostic). Determinism comes from temperature 0.1 + the fixed
  # seed, not from mocking or record/replay.
  #
  # It drives the exact same LLM::Turn as production — only the observation differs:
  # the Job streams chunks, we capture the tool sequence.
  class Runner
    # Everything under these paths changes what the agent receives or what it is
    # judged against. The git state of exactly these is what a later reader needs
    # to answer "was this already fixed when that run happened?".
    CONTEXT_PATHS = %w[
      app/models/llm
      app/content/theory
      test/amg/lib/seed.rb
      test/amg/scenarios.yml
      test/amg/reference_data.md
    ].freeze

    def initialize(scenarios, model: nil)
      @scenarios = scenarios
      @model = model.to_s.presence || LLM::ModelConfig.default_id
      @system_prompts = {}
    end

    def execute
      provenance = capture_provenance   # before the run: the tree can move under us
      results = @scenarios.map { |scenario| run_scenario(scenario) }

      {
        model: @model,
        temperature: LLM::Turn::DEFAULT_TEMPERATURE,
        provider_order: LLM::Turn::PROVIDER_ORDER,
        # Run-level, because the per-scenario copy is stripped from the fragments
        # the judge reads — see the rake. More than one name here means the engine
        # changed under the run.
        served_by: results.flat_map { |result| Array(result[:served_by]) }.uniq,
        scenarios_executed: @scenarios.size,
        provenance: provenance,
        system_prompts: @system_prompts,
        results: results
      }
    end

    private

    def run_scenario(scenario)
      user = AMG::Seed.run              # fresh baseline per scenario — no leakage
      Current.user = user
      chat = user.chats.create!(generated_on: Date.current)
      turns = Array(scenario[:message].presence || scenario[:turns])
      tool_calls = []
      responses = []
      thinking = []
      prompt_digests = []
      served = []
      current_turn = 0
      started = monotonic

      # Register capture ONCE. ruby_llm memoizes the underlying chat across turns
      # and before_tool_call APPENDS, so registering per turn would double-count on
      # later turns and misattribute them. Prime the model so to_llm is built.
      chat.with_model(@model)
      chat.before_tool_call { |tc| tool_calls << { turn: current_turn, tool: tc.name.to_s, params: tc.arguments } }
      chat.after_tool_result { |result| attach_result(tool_calls, result) }
      chat.after_message { |message| served << provider_of(message) }

      turns.each_with_index do |text, i|
        current_turn = i + 1
        # Per TURN, not per scenario: with_instructions REPLACES the persisted
        # system message, so a scenario that writes the profile (update_weight,
        # update_goal) runs turn 2 under a different prompt than turn 1.
        prompt_digests << remember_system_prompt(chat.user)
        # Scope this turn's capture by message id: without the mark, a turn that
        # ends with no text re-attributes the PREVIOUS turn's reply and nothing
        # in the raw marks the duplicate as an artifact.
        mark = chat.messages.maximum(:id).to_i
        chat.create_user_message(text)
        LLM::Turn.call(chat, model: @model)
        responses << turn_reply(chat, mark)
        thinking << turn_thinking(chat, mark)
      end

      base(scenario, turns).merge(
        status: "ok", tool_calls: tool_calls, responses: responses, thinking: thinking,
        system_prompt_digests: prompt_digests, served_by: served.compact.uniq,
        tokens: token_totals(chat), duration_seconds: (monotonic - started).round(2), error: nil
      )
    rescue StandardError => e
      # A failed scenario still ships every turn that worked — a 429 on turn 2
      # must not discard the already-paid-for turn 1. Array() covers a failure
      # raised before the captures are initialized (e.g. inside the seed).
      base(scenario, Array(scenario[:message].presence || scenario[:turns])).merge(
        status: "error", error: "#{e.class}: #{e.message}", backtrace: e.backtrace&.first(4),
        tool_calls: Array(tool_calls), responses: Array(responses),
        thinking: Array(thinking), system_prompt_digests: Array(prompt_digests),
        served_by: Array(served).compact.uniq
      )
    ensure
      Current.reset
    end

    def base(scenario, turns)
      { id: scenario[:id], type: scenario[:type], tags: scenario[:tags],
        turns: turns, reference: scenario[:reference].to_s.strip }
    end

    # What the agent was actually TOLD, so a verdict stays readable months later:
    # which prompt produced these answers, which tool descriptions it chose from,
    # and which commit (clean or not) the whole thing ran on. Without it a
    # diagnostic can only be compared to another diagnostic from memory.
    def capture_provenance
      tools = tool_signatures
      { git: git_state, tools: tools, tools_digest: digest(tools.to_json) }
    end

    # Name, description and the parameter JSON Schema — literally the tool
    # definition the model picks from, not a summary of it.
    def tool_signatures
      LLM::Tools.all.map do |klass|
        tool = klass.new
        { name: tool.name, description: tool.description.to_s, params: tool.params_schema }
      end
    end

    # Deduplicated by content: 49 scenarios share one prompt, so the raw stores
    # the text once and each turn keeps only its digest.
    def remember_system_prompt(user)
      text = LLM::Instructions.call(user)
      digest(text).tap { |key| @system_prompts[key] ||= text }
    end

    # A clean SHA reconstructs everything through git. A dirty tree is the normal
    # state mid-optimization (you edit base.md, you run, you don't commit), so
    # say so loudly and name the files — the SHA alone would be a lie.
    def git_state
      sha = git("rev-parse", "HEAD")
      return { available: false } if sha.blank?

      changed = git("status", "--porcelain", "--", *CONTEXT_PATHS).to_s.lines.map(&:strip)
      { available: true, sha: sha, dirty: changed.any?, dirty_files: changed,
        diff_stat: (git("diff", "HEAD", "--stat", "--", *CONTEXT_PATHS) if changed.any?) }
    end

    def git(*args)
      out = IO.popen([ "git", "-C", Rails.root.to_s, *args ], err: File::NULL, &:read)
      $?&.success? ? out.strip : nil
    rescue StandardError
      nil
    end

    def digest(text) = Digest::SHA256.hexdigest(text.to_s)[0, 12]

    # Tools usually run one at a time here, so pair a result with the latest call
    # that has none yet; never overwrite.
    def attach_result(tool_calls, result)
      pending = tool_calls.reverse.find { |c| !c.key?(:result) }
      pending[:result] = result.to_s.truncate(1500) if pending
    end

    # WHICH backend answered. An OpenRouter model id is served by ~18 engines that
    # reply differently to the same prompt, so "the model" in a diagnostic header
    # is not enough to make two runs comparable — `LLM::Turn` asks for the routing
    # metadata and this reads it back. A tool loop produces messages with no HTTP
    # response of their own (the tool result), hence the nil tolerance.
    def provider_of(message)
      body = message.raw&.body
      return unless body.is_a?(Hash)

      endpoints = body.dig("openrouter_metadata", "endpoints", "available")
      Array(endpoints).find { |endpoint| endpoint["selected"] }&.dig("provider")
    end

    # Everything the agent said THIS turn, joined — preambles before a tool call
    # included, which is what a real user saw streamed. nil when the turn ended
    # with no text: that is agent behaviour and must be recorded as such.
    def turn_reply(chat, mark)
      turn_messages(chat, mark).where.not(content: [ nil, "" ]).pluck(:content).join("\n\n").presence
    end

    # The model's reasoning, when the provider returns it. Never part of the
    # judged fragment — the rake splits it into a sidecar for the optimizer:
    # the judge grades what the user saw, and the user never saw this.
    def turn_thinking(chat, mark)
      turn_messages(chat, mark).where.not(thinking_text: [ nil, "" ]).pluck(:thinking_text).join("\n\n").presence
    end

    def turn_messages(chat, mark)
      chat.messages.where(role: "assistant").where("id > ?", mark).order(:id)
    end

    def token_totals(chat)
      assistant = chat.messages.where(role: "assistant")
      { input: assistant.sum(:input_tokens).to_i, output: assistant.sum(:output_tokens).to_i }
    end

    def monotonic = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  end
end
