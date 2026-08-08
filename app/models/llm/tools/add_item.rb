module LLM
  module Tools
    class AddItem < Base
      description "Add a food item to an existing diary entry. If the name " \
                  "matches a catalog food (case-insensitive), its values are " \
                  "snapshotted onto the item; otherwise the item is logged " \
                  "without values. Record a quantity only when the user gave one."
      param :entry_id, type: :integer, desc: "The entry to add to, from list_day."
      param :name, desc: "The food, exactly as the user said it."
      param :quantity, type: :number, desc: "Optional amount, only if the user stated it.", required: false
      param :unit, desc: "Optional, one of: g, ml, unit.", required: false

      def execute(entry_id:, name:, quantity: nil, unit: nil)
        entry = find_entry(entry_id)
        return entry_not_found(entry_id) unless entry

        food = user.foods.where("LOWER(name) = ?", name.to_s.strip.downcase).first
        item = entry.meal_items.new(name: name.to_s.strip, quantity: quantity, unit: unit, food: food)
        return "Error: could not add the item — #{item.errors.full_messages.to_sentence}." unless item.save

        [ "ADDED — #{Presenters::MealItem.line(item)} to #{entry.title.inspect} #{Presenters::Utils.id_tag(:entry, entry.id)}",
          catalog_fact(food, item, name) ].join("\n")
      end

      private

      def catalog_fact(food, item, name)
        return "No catalog food named #{name.inspect} — logged without values." if food.nil?
        return "Linked to catalog food #{food.name.inspect}, which has no nutritional values either." if item.calories.nil?

        "Values snapshotted from catalog food #{food.name.inspect} — they already count toward the day's totals."
      end
    end
  end
end
