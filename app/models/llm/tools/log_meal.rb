module LLM
  module Tools
    class LogMeal < Base
      description "Log a meal in the user's diary: creates a titled entry with no " \
                  "items and no nutritional values. Returns the created entry. " \
                  "Only a title is required."
      param :title, desc: "The dish as the user named it — 'Tortilla francesa', " \
                          "never the meal slot ('Cena': that goes in meal_type).", required: true
      param :meal_type, desc: "Optional, one of: breakfast, lunch, snack, dinner.", required: false
      param :date, desc: "Optional day in YYYY-MM-DD. Defaults to today.", required: false

      def execute(title:, meal_type: nil, date: nil)
        day = parse_date(date)
        return invalid_date(date) unless day

        entry = user.meal_entries.new(title: title.to_s.strip, meal_type: meal_type.presence)
        entry.eaten_at = entry.default_eaten_at(day)
        return "Error: could not log the meal — #{entry.errors.full_messages.to_sentence}." unless entry.save

        [ "LOGGED — #{titled(entry)} on #{entry.eaten_at.to_date} #{Presenters::Utils.id_tag(:entry, entry.id)}",
          "The entry has no items and no nutritional values yet." ].join("\n")
      end

      private

      def titled(entry)
        entry.meal_type ? "#{entry.title.inspect} (#{entry.meal_type})" : entry.title.inspect
      end
    end
  end
end
