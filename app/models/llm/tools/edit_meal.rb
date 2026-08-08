module LLM
  module Tools
    class EditMeal < Base
      description "Edit a diary entry: retitle it, change its meal type or move " \
                  "it to another day. Only provided fields change. Get entry ids " \
                  "from list_day."
      param :entry_id, type: :integer, desc: "The entry to edit, from list_day."
      param :title, desc: "New title.", required: false
      param :meal_type, desc: "New meal type, one of: breakfast, lunch, snack, dinner.", required: false
      param :date, desc: "New day in YYYY-MM-DD.", required: false

      def execute(entry_id:, title: nil, meal_type: nil, date: nil)
        entry = find_entry(entry_id)
        return entry_not_found(entry_id) unless entry
        return "Error: nothing to change — provide at least one field." if title.nil? && meal_type.nil? && date.nil?

        if date
          day = parse_date(date)
          return invalid_date(date) unless day
        end

        entry.title = title.to_s.strip unless title.nil?
        entry.meal_type = meal_type unless meal_type.nil?
        entry.eaten_at = entry.default_eaten_at(day) if date
        return "Error: could not update — #{entry.errors.full_messages.to_sentence}." unless entry.save

        "UPDATED — #{Presenters::MealEntry.line(entry)} on #{entry.eaten_at.to_date}"
      end
    end
  end
end
