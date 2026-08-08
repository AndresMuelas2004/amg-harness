module LLM
  module Tools
    class EditFood < Base
      description "Edit a catalog food: name, serving basis or values. This " \
                  "changes the catalog only — diary items already logged keep " \
                  "their snapshot (edit_item fixes those). Only provided fields " \
                  "change. Get food ids from list_foods."
      param :food_id, type: :integer, desc: "The food to edit, from list_foods."
      param :name, desc: "New name.", required: false
      param :serving_kind, desc: "New basis: weight, volume or unit.", required: false
      param :calories, type: :number, desc: "kcal per basis.", required: false
      param :protein_g, type: :number, desc: "Protein in grams per basis.", required: false
      param :carbs_g, type: :number, desc: "Carbs in grams per basis.", required: false
      param :fat_g, type: :number, desc: "Fat in grams per basis.", required: false

      def execute(food_id:, **changes)
        food = find_food(food_id)
        return food_not_found(food_id) unless food

        given = changes.compact
        return "Error: nothing to change — provide at least one field." if given.empty?

        given[:name] = given[:name].to_s.strip if given.key?(:name)
        return "Error: could not update the food — #{food.errors.full_messages.to_sentence}." unless food.update(given)

        linked = food.meal_items.count
        lines = [ "UPDATED — #{Presenters::Food.line(food)}" ]
        lines << "#{linked} diary item(s) reference this food and keep their old snapshot." if linked.positive?
        lines.join("\n")
      end
    end
  end
end
