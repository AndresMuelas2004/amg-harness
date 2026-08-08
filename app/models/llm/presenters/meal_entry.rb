module LLM
  module Presenters
    # One diary entry: the user's own title, then the stored fields under the
    # names the write tools take them by. The title is the only part of the line
    # that is the user's — everything bracketed is the app talking to itself.
    # An entry with no items is a food without values — the line says so.
    module MealEntry
      extend self

      def line(entry)
        type = "[meal_type: #{entry.meal_type}] " if entry.meal_type
        header = "#{entry.title} #{type}#{Utils.id_tag(:entry, entry.id)}"
        entry.meal_items.empty? ? "#{header} — no items, no nutritional values" : header
      end

      def block(entry)
        lines = [ "- #{line(entry)}" ]
        entry.meal_items.each { |item| lines << "  - #{MealItem.line(item)}" }
        lines.join("\n")
      end
    end
  end
end
