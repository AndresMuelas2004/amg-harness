module LLM
  module Tools
    class EditItem < Base
      description "Edit a diary item in place: name, quantity, unit or " \
                  "nutritional values. This is how an already-logged item gets " \
                  "its values — editing the catalog food does NOT touch logged " \
                  "items (they keep their snapshot). Only provided fields change. " \
                  "Quantity is informational: changing it alone never rescales the " \
                  "item's values, and the day's totals stay as they were."
      param :item_id, type: :integer, desc: "The item to edit, from list_day."
      param :name, desc: "New name.", required: false
      param :quantity, type: :number, desc: "Amount eaten.", required: false
      param :unit, desc: "One of: g, ml, unit.", required: false
      param :calories, type: :number, desc: "kcal, as the user gave them.", required: false
      param :protein_g, type: :number, desc: "Protein in grams.", required: false
      param :carbs_g, type: :number, desc: "Carbs in grams.", required: false
      param :fat_g, type: :number, desc: "Fat in grams.", required: false

      def execute(item_id:, **changes)
        item = find_item(item_id)
        return item_not_found(item_id) unless item

        given = changes.compact
        return "Error: nothing to change — provide at least one field." if given.empty?

        given[:name] = given[:name].to_s.strip if given.key?(:name)
        return "Error: could not update the item — #{item.errors.full_messages.to_sentence}." unless item.update(given)

        "UPDATED — #{Presenters::MealItem.line(item)} in #{item.meal_entry.title.inspect} " \
          "#{Presenters::Utils.id_tag(:entry, item.meal_entry_id)}"
      end
    end
  end
end
