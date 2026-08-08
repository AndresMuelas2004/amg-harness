module LLM
  module Tools
    class ReadTheory < Base
      description "FitMeal's nutrition theory — the canonical basis for any " \
                  "dietary advice in this app. Read the approach matching the " \
                  "user's goal before advising on how to eat, targets or " \
                  "progress. Approaches: balanced (the base), cut (fat loss), " \
                  "bulk (muscle gain)."
      param :approach, desc: "One of: balanced, bulk, cut. Defaults to the user's goal.", required: false

      def execute(approach: nil)
        key = approach.presence || user.goal
        if key.blank?
          return "Error: no approach given and the user has no goal set — " \
                 "pass one of: balanced, bulk, cut."
        end

        theory = ::Theory.find(key)
        return "Error: unknown approach #{key.inspect} — one of: balanced, bulk, cut." unless theory

        locale = user.language.presence || I18n.default_locale
        "## FitMeal theory — #{key} (#{locale})\n\n#{theory.markdown(locale)}"
      end
    end
  end
end
