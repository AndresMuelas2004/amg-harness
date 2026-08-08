module LLM
  # The tools the agent can call — US-13 parity over the user's own data. Diary,
  # catalog, profile and theory; vision (photo → food) is a later iteration.
  module Tools
    def self.all
      [
        LogMeal, EditMeal, DeleteMeal,
        AddItem, EditItem, RemoveItem,
        ListDay, DayTotals,
        ListFoods, AddFood, EditFood, DeleteFood,
        UpdateProfile, ReadTheory
      ]
    end
  end
end
