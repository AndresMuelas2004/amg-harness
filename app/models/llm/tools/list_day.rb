module LLM
  module Tools
    class ListDay < Base
      description "List the user's diary for a day: meals (entries) and the foods " \
                  "(items) inside them, with recorded quantities and nutritional " \
                  "values. A recorded quantity is informational: it is the plain " \
                  "note the user typed, and the item's values are a snapshot that " \
                  "does not scale with it — the item counts the values shown here " \
                  "whatever the quantity says. The entry and item ids it returns " \
                  "are arguments for the write tools, not facts about the day: " \
                  "they name nothing the user can see on screen."
      param :date, desc: "Optional day in YYYY-MM-DD. Defaults to today.", required: false

      def execute(date: nil)
        day = parse_date(date)
        return invalid_date(date) unless day

        entries = user.meal_entries.for_day(day).ordered.includes(:meal_items)
        return "## Diary for #{day} — empty\n\nNo meals have been logged for this day." if entries.empty?

        [ header(day, entries), "", *entries.map { |entry| Presenters::MealEntry.block(entry) } ].join("\n")
      end

      private

      # An entry with no items still holds one food (without values) in the
      # user's eyes — count it, so the header never understates the day.
      def header(day, entries)
        foods = entries.sum { |entry| [ entry.meal_items.size, 1 ].max }
        "## Diary for #{day} — #{entries.size} #{'meal'.pluralize(entries.size)}, " \
          "#{foods} #{'food'.pluralize(foods)}"
      end
    end
  end
end
