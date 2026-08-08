module LLM
  module Tools
    class AddFood < Base
      description "Create a food in the user's catalog. Values are optional and " \
                  "per the serving basis — record only what the user gave, never " \
                  "an estimate. Diary items snapshot these values when logged."
      param :name, desc: "The food's name, as the user said it."
      param :serving_kind, desc: "Optional basis the values refer to: weight (per 100 g), " \
                                 "volume (per 100 ml) or unit (per unit).", required: false
      param :calories, type: :number, desc: "kcal per basis.", required: false
      param :protein_g, type: :number, desc: "Protein in grams per basis.", required: false
      param :carbs_g, type: :number, desc: "Carbs in grams per basis.", required: false
      param :fat_g, type: :number, desc: "Fat in grams per basis.", required: false

      def execute(name:, serving_kind: nil, calories: nil, protein_g: nil, carbs_g: nil, fat_g: nil)
        food = user.foods.new(name: name.to_s.strip, serving_kind: serving_kind.presence,
                              calories: calories, protein_g: protein_g, carbs_g: carbs_g, fat_g: fat_g)
        return "Error: could not create the food — #{food.errors.full_messages.to_sentence}." unless food.save

        "CREATED — #{Presenters::Food.line(food)}"
      end
    end
  end
end
