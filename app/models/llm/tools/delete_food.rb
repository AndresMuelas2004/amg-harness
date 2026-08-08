module LLM
  module Tools
    class DeleteFood < Base
      description "Delete a food from the catalog. Irreversible for the catalog; " \
                  "diary items that used it keep their snapshot — only their " \
                  "catalog link is removed. Get food ids from list_foods."
      param :food_id, type: :integer, desc: "The food to delete, from list_foods."

      def execute(food_id:)
        food = find_food(food_id)
        return food_not_found(food_id) unless food

        linked = food.meal_items.count
        name = food.name
        food.destroy!

        header = "DELETED — food #{name.inspect} from the catalog."
        return "#{header}\nNo diary items referenced it." if linked.zero?

        "#{header}\n#{linked} diary item(s) keep their snapshot; their catalog link was removed."
      end
    end
  end
end
