# Reads a packaged food off its photos — what it is, and its nutrition table — in
# ONE vision-model call. A model that *sees* the label beats transcribing it and
# parsing the text afterwards: the two-column layout and the indented sub-rows are
# exactly what tell "of which sugars" apart from "carbohydrate", and linearising
# the page throws that away.
#
# Nothing is persisted here and no Food is touched. The caller gets a Result back
# and decides what to do with it — the form renders it for the person to review
# and correct before saving. The model proposes; the person disposes.
class Food
  class ExtractFromPhotos
    extend Callable

    PROMPT_PATH = Rails.root.join("app/models/llm/prompts/food_extraction.md")
    LANGUAGE_NAMES = { "es" => "Spanish", "en" => "English" }.freeze

    # Low temperature: this is a reading task. The same label has to yield the
    # same numbers twice — we want fidelity, not variance.
    TEMPERATURE = 0.1

    # Someone is watching a spinner and a worker is held for the duration, so the
    # gem's 5-minute default with 3 retries is far too patient: one retry covers a
    # blip, and the whole thing gives up inside a minute. A read that hasn't
    # landed by then isn't coming.
    TIMEOUT = 30
    MAX_RETRIES = 1

    # Below this, an "ok" is the model hedging, not a clean read. Never upgrades
    # anything the other way — a low-confidence :partial stays :partial.
    CONFIDENCE_FLOOR = 0.5

    # Not yet calibrated against real numbers — the per-call log below (duration,
    # tokens) is what will tell us whether this needs to move. 2000 is a
    # reasonable starting cap for a label photo, not a measured one.
    MAX_IMAGE_SIDE = 2000

    # The Food fields an extraction may fill, in label order.
    FIELDS = %i[
      name brand description serving_kind
      calories fat_g saturated_fat_g carbs_g sugars_g fiber_g protein_g salt_g
    ].freeze

    # A clean `ok` has to earn it: without these the model read a package but not
    # its table, which is `partial` however confident it sounds.
    CORE_FIELDS = %i[ name calories fat_g carbs_g protein_g ].freeze

    STATUSES = { "ok" => :ok, "partial" => :partial, "unreadable" => :unreadable }.freeze

    # What the caller gets back. `attributes` holds only what was actually read —
    # a field the model returned null for is simply absent, so assigning it onto a
    # Food never blanks something the person had already typed.
    Result = Data.define(:status, :attributes, :issues, :confidence) do
      def self.failed(issue)
        new(status: :unreadable, attributes: {}, issues: [ issue ], confidence: nil)
      end
    end

    # The chat arrives from outside, like LLM::Turn's does: a one-shot PORO, not
    # persisted. Tests hand in their own and never touch the network.
    def initialize(images, chat: default_chat)
      @images = Array(images)
      @chat = chat
    end

    # Faraday's errors are the transport ones (timeout, connection refused) that
    # ruby_llm re-raises unwrapped; RubyLLM::Error covers what the provider
    # answered. Anything else is our bug and should surface as one.
    def call
      started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      message = read_label
      result = build_result(message.content)
      log_extraction(result, message, started_at)
      result
    rescue RubyLLM::Error, Faraday::Error
      result = Result.failed(:service_unavailable)
      log_extraction(result, nil, started_at)
      result
    end

    private

    # `assume_model_exists` skips the model registry, which only carries what the
    # agent uses. Nothing to seed or refresh per environment, and swapping the
    # model stays a one-string edit in ModelConfig. We give up the catalog's
    # pricing on this call — no loss, since this chat is thrown away and records
    # no message to cost in the first place.
    def default_chat
      impatient = RubyLLM.context do |config|
        config.request_timeout = TIMEOUT
        config.max_retries = MAX_RETRIES
      end

      impatient.chat(model: LLM::ModelConfig.vision_default_id,
                     provider: :openrouter, assume_model_exists: true)
    end

    def read_label
      @chat
        .with_temperature(TEMPERATURE)
        .with_schema(ExtractionSchema)
        .ask(prompt, with: processed_images)
    end

    # Same shape as the agent's instructions: the stable prompt is a versioned
    # file, and the one thing that varies is appended.
    def prompt
      [ File.read(PROMPT_PATH).strip, language_line ].join("\n\n")
    end

    def language_line
      name = LANGUAGE_NAMES.fetch(I18n.locale.to_s, "Spanish")
      "## Output language\n\nWrite `description` in #{name}."
    end

    # With a schema set, the provider hands back a parsed Hash (string keys). A
    # String means the JSON came back malformed — practically the same outcome as
    # the service being down: nothing usable, worth retrying.
    def build_result(content)
      return Result.failed(:service_unavailable) unless content.is_a?(Hash)

      attributes = extracted_attributes(content)
      model_issues = reported_issues(content)
      # A model that's already given up on the photo has nothing worth cross-
      # checking: running the sanity check on values about to be discarded would
      # just add confusing warnings on top of "we couldn't read this".
      issues = content["status"] == "unreadable" ? model_issues : (model_issues + ExtractionSanityCheck.call(attributes)).uniq
      status = status_for(content, attributes, issues)

      Result.new(
        status: status,
        # An unreadable read fills nothing, whatever stray values tagged along.
        attributes: status == :unreadable ? {} : attributes,
        issues: issues,
        confidence: content["confidence"]
      )
    end

    def extracted_attributes(content)
      FIELDS.index_with { |field| content[field.to_s] }.compact_blank
    end

    # Only codes we can translate. The schema's enum already constrains the model,
    # but a provider that ignored it would otherwise put a raw key on screen.
    def reported_issues(content)
      Array(content["issues"]).map { |code| code.to_s.to_sym } & ExtractionSchema::ISSUE_CODES
    end

    # The model's own verdict, downgraded when what it returned doesn't back it
    # up. Never upgraded: it knows what it couldn't see, we don't.
    def status_for(content, attributes, issues)
      status = STATUSES.fetch(content["status"], :partial)
      return status unless status == :ok
      return :partial if issues.any? || CORE_FIELDS.any? { |field| attributes[field].nil? }
      return :partial if low_confidence?(content["confidence"])

      :ok
    end

    def low_confidence?(confidence)
      confidence && confidence < CONFIDENCE_FLOOR
    end

    # Downscaled to what a label needs to be read, not the resolution a phone
    # camera hands us: less to upload, less for the provider to bill as image
    # tokens.
    def processed_images
      @images.map { |image| resized(image) }
    end

    # A corrupt file, or (in tests) a string that isn't a real path, is not a
    # reason to fail the whole read — that one photo just travels at its
    # original size instead.
    def resized(image)
      ImageProcessing::Vips.source(image)
                            .resize_to_limit(MAX_IMAGE_SIDE, MAX_IMAGE_SIDE)
                            .convert("jpeg")
                            .saver(quality: 85)
                            .call
    rescue Vips::Error
      image
    end

    # One line per call: duration and token counts are what will let us size
    # MAX_IMAGE_SIDE and TIMEOUT from real numbers instead of guesses.
    def log_extraction(result, message, started_at)
      duration_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1000).round

      Rails.logger.info(
        "[FoodExtraction] status=#{result.status} photos=#{@images.size} " \
        "duration_ms=#{duration_ms} model=#{LLM::ModelConfig.vision_default_id} " \
        "input_tokens=#{message&.input_tokens || "n/a"} output_tokens=#{message&.output_tokens || "n/a"}"
      )
    end
  end
end
