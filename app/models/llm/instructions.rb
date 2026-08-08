module LLM
  # Builds the agent's system prompt: the stable persona/principles from
  # prompts/base.md, plus a small live block of context about the person being
  # helped. The user's *data* (diary, foods) is NOT embedded here — the agent
  # reads it through tools. Only stable, cheap context lives in the prompt.
  class Instructions
    extend Callable

    BASE_PATH = Rails.root.join("app/models/llm/prompts/base.md")
    LANGUAGE_NAMES = { "es" => "Spanish", "en" => "English" }.freeze
    GOAL_PHRASES = {
      "balanced" => "balanced eating",
      "bulk" => "bulking (muscle gain)",
      "cut" => "cutting (fat loss)"
    }.freeze

    def initialize(user)
      @user = user
    end

    def call
      [ File.read(BASE_PATH).strip, context ].join("\n\n")
    end

    private

    def context
      [ "## Context", *context_lines ].join("\n")
    end

    def context_lines
      [ today_line, person_line, language_line, goal_line, profile_line ].compact
    end

    def today_line
      "Today is #{Date.current.strftime('%A, %-d %B %Y')}."
    end

    def person_line
      "You are helping #{@user.name}." if @user.name.present?
    end

    def language_line
      name = LANGUAGE_NAMES.fetch(@user.language, "Spanish")
      "They speak #{name} — reply in #{name}."
    end

    def goal_line
      return if @user.goal.blank?

      "Their goal: #{GOAL_PHRASES.fetch(@user.goal, @user.goal)}."
    end

    def profile_line
      bits = []
      bits << "sex #{@user.sex}" if @user.sex.present?
      bits << "age #{age}" if age
      bits << "height #{@user.height_cm} cm" if @user.height_cm.present?
      bits << "weight #{format('%g', @user.weight_kg.to_f)} kg" if @user.weight_kg.present?

      "Profile: #{bits.join(', ')}." if bits.any?
    end

    def age
      dob = @user.date_of_birth
      return if dob.blank?

      today = Date.current
      today.year - dob.year - (today.strftime("%m%d") < dob.strftime("%m%d") ? 1 : 0)
    end
  end
end
