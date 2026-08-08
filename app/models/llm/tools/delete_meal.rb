module LLM
  module Tools
    class DeleteMeal < Base
      description "Delete a diary entry AND every item inside it. Irreversible. " \
                  "Get the entry id from list_day. What has to be certain is the " \
                  "entry the user means — the one its title, its meal and its day " \
                  "pick out; the id is only how this tool takes it."
      param :entry_id, type: :integer, desc: "The entry to delete, from list_day."

      def execute(entry_id:)
        entry = user.meal_entries.includes(:meal_items).find_by(id: entry_id)
        return entry_not_found(entry_id) unless entry

        names = entry.meal_items.map(&:name)
        header = "DELETED — #{titled(entry)} on #{entry.eaten_at.to_date}"
        entry.destroy!

        return header if names.empty?

        "#{header}\nIts #{names.size} item(s) went with it: #{names.join(', ')}."
      end

      private

      def titled(entry)
        entry.meal_type ? "#{entry.title.inspect} (#{entry.meal_type})" : entry.title.inspect
      end
    end
  end
end
