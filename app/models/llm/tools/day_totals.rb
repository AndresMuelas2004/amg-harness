module LLM
  module Tools
    class DayTotals < Base
      description "Compute total calories and macros the user ate on a day. Sums " \
                  "only foods that carry nutritional values and reports coverage, " \
                  "naming any food left out."
      param :date, desc: "Optional day in YYYY-MM-DD. Defaults to today.", required: false

      def execute(date: nil)
        day = parse_date(date)
        return invalid_date(date) unless day

        entries = user.meal_entries.for_day(day).includes(:meal_items)
        return "No meals logged for #{day}." if entries.empty?

        items = entries.flat_map(&:meal_items)
        valued = items.select { |item| item.calories.present? }
        missing = missing_foods(entries, items)

        if valued.empty?
          return "For #{day}: #{missing.size} food(s) logged, but none carry " \
                 "nutritional values, so no totals can be computed. " \
                 "Missing values: #{missing.join(', ')}."
        end

        [ totals_line(day, valued), coverage_line(valued, missing) ].join("\n")
      end

      private

      # Foods the user sees that the sum can't count: items without values, plus
      # entries with no items at all (a titled meal is a food without values).
      def missing_foods(entries, items)
        items.select { |item| item.calories.nil? }.map(&:name) +
          entries.select { |entry| entry.meal_items.empty? }.map(&:title)
      end

      def totals_line(day, valued)
        "Totals for #{day} — #{sum(valued, :calories)} kcal, " \
          "protein #{sum(valued, :protein_g)} g, " \
          "carbs #{sum(valued, :carbs_g)} g, " \
          "fat #{sum(valued, :fat_g)} g"
      end

      def sum(items, field)
        Presenters::Utils.fmt(items.sum { |item| item.public_send(field).to_f })
      end

      def coverage_line(valued, missing)
        total = valued.size + missing.size
        return "Coverage: all #{total} #{'food'.pluralize(total)} counted." if missing.empty?

        "Coverage: #{valued.size} of #{total} foods counted. " \
          "Missing values: #{missing.join(', ')}."
      end
    end
  end
end
