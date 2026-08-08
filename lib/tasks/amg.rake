# AMG — the agent's development & regression harness. Runs scenarios against the
# real agent and writes raw results for the skill (Claude) to judge.
#
#   bin/rails amg:seed                          # (re)build the disposable account
#   bin/rails amg:run                           # all scenarios, default model
#   bin/rails amg:run SCENARIOS=read_today
#   bin/rails amg:run SCENARIOS=read_today,log_dinner MODEL=anthropic/claude-haiku-4.5
#   bin/rails amg:run DATASET=test/amg/generated/<ts>/candidates.yml   # a staging batch
#
# NOTE: amg:run makes REAL LLM calls (costs money). It is NOT part of `bin/rails
# test` — the harness files are plain `.rb`, not `*_test.rb`, so the suite ignores
# them. One exception, on purpose: test/amg/reference_data_test.rb guards the answer
# key against the seed and makes no LLM call at all, so it belongs in CI.
namespace :amg do
  task seed: :environment do
    require_relative "../../test/amg/lib/seed"
    user = AMG::Seed.run
    puts "AMG seeded: #{user.email_address} — #{user.foods.count} foods, " \
         "#{user.meal_entries.count} meal entries today."
  end

  task run: :environment do
    require_relative "../../test/amg/lib/seed"
    require_relative "../../test/amg/lib/runner"

    # A staging batch from the generation pipeline runs through the same engine as the
    # curated set — same seed, same judging — without being in it. Promotion to
    # scenarios.yml stays a human decision (see the amg-escenarios skill).
    dataset = ENV["DATASET"].presence ? Rails.root.join(ENV["DATASET"]) : AMG::SCENARIOS_PATH
    abort "Dataset not found: #{dataset}" unless File.exist?(dataset)

    all = YAML.load_file(dataset, symbolize_names: true).fetch(:scenarios)
    wanted = ENV["SCENARIOS"].to_s.strip
    selected =
      if wanted.empty? || wanted == "all"
        all
      else
        ids = wanted.split(",").map(&:strip)
        all.select { |s| ids.include?(s[:id].to_s) }
      end
    abort "No scenarios matched #{wanted.inspect}. Known: #{all.map { |s| s[:id] }.join(', ')}" if selected.empty?

    relative_dataset = dataset.relative_path_from(Rails.root).to_s
    puts "AMG: running #{selected.size} scenario(s) on #{ENV['MODEL'].presence || LLM::ModelConfig.default_id} " \
         "(real LLM calls)…"
    # Said out loud only when it is not the curated set: a staging run graded as if it
    # were scenarios.yml is the one confusion this flag can cause.
    puts "Dataset: #{relative_dataset} (NOT the curated set)" unless dataset == AMG::SCENARIOS_PATH
    puts "\n"

    run = AMG::Runner.new(selected, model: ENV["MODEL"]).execute

    run[:results].each do |r|
      if r[:status] == "error"
        puts "  [ERR]  #{r[:id]} — #{r[:error]}"
      else
        tools = r[:tool_calls].map { |c| c[:tool] }.join(", ")
        puts "  [ok]   #{r[:id]} (#{r[:duration_seconds]}s) tools: #{tools.presence || '—'}"
      end
    end

    tokens_in  = run[:results].sum { |r| r.dig(:tokens, :input).to_i }
    tokens_out = run[:results].sum { |r| r.dig(:tokens, :output).to_i }
    errors = run[:results].count { |r| r[:status] == "error" }

    stamp = Time.current.strftime("%Y-%m-%d_%H%M%S")
    FileUtils.mkdir_p(AMG::RAW_DIR)
    path = AMG::RAW_DIR.join("#{stamp}.json")
    # `dataset` is run-level, like `model`: the fragments the judge reads are written
    # from run[:results] and are born without it.
    File.write(path, JSON.pretty_generate(run.merge(timestamp: stamp, dataset: relative_dataset)))

    # One file per scenario: a judge reads only the batch it was given, not the whole
    # run (2000 lines for 8 scenarios). The fragment deliberately drops the run-level
    # `model` — the judge must not know which model produced the replies — the
    # `served_by`, which names the backend and would narrow the model just as
    # effectively, and the `thinking`, split into a sidecar for the optimizer: the
    # judge grades what the user saw, and the user never saw the reasoning. (The
    # aggregate, already written above, keeps all three.)
    fragment_dir = AMG::RAW_DIR.join(stamp)
    FileUtils.mkdir_p(fragment_dir)
    run[:results].each do |result|
      result.delete(:served_by)
      thinking = result.delete(:thinking)
      if thinking&.any?(&:present?)
        File.write(fragment_dir.join("#{result[:id]}.thinking.json"),
                   JSON.pretty_generate(id: result[:id], thinking: thinking))
      end
      File.write(fragment_dir.join("#{result[:id]}.json"), JSON.pretty_generate(result))
    end

    puts "\nAMG: #{selected.size - errors} ok, #{errors} error(s). " \
         "Tokens: #{tokens_in} in / #{tokens_out} out."
    puts "Context: #{amg_context_line(run)}"
    puts "Raw results → #{path.relative_path_from(Rails.root)}"
    puts "Per-scenario  → #{fragment_dir.relative_path_from(Rails.root)}/<id>.json"
    puts "Next: read the raw JSON and write the diagnostic (see the amg skill)."
  end
end

# The provenance stamp, on screen the moment the run ends: which commit it ran
# on (and whether the tree was dirty), the digests of the exact prompt and tool
# definitions the agent received, and which backend actually answered. Copy it
# into the diagnostic — it is what makes two runs comparable weeks apart, once
# the raw JSON is long gone.
def amg_context_line(run)
  git = run.dig(:provenance, :git) || {}
  return "git state unavailable" unless git[:available]

  dirty = git[:dirty] ? " DIRTY (#{git[:dirty_files].size} uncommitted)" : ""
  "#{git[:sha][0, 7]}#{dirty} · prompt #{run[:system_prompts].keys.join(', ')} " \
    "· tools #{run.dig(:provenance, :tools_digest)} · #{amg_served_by(run)}"
end

# The engine, said out loud. One name is the normal case. Two or more means a
# fallback swapped the engine mid-run, and since backends answer the same prompt
# differently, any before/after comparison spanning that swap measures the
# router as much as the change under test — so it shouts rather than informs.
def amg_served_by(run)
  served = Array(run[:served_by])
  case served.size
  when 0 then "served by unknown (no routing metadata)"
  when 1 then "served by #{served.first}"
  else "SERVED BY #{served.size} BACKENDS (#{served.join(', ')}) — comparisons across this run are not like-for-like"
  end
end
