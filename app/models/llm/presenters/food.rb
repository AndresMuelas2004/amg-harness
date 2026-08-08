module LLM
  module Presenters
    # One catalog food as facts: values on their serving basis, or their absence
    # named. Extended values (fiber, salt…) stay on screen; the agent works with
    # the core four.
    module Food
      extend self

      BASIS = { "weight" => "per 100 g", "volume" => "per 100 ml", "unit" => "per unit" }.freeze

      def line(food)
        "#{food.name} — #{values(food)} #{Utils.id_tag(:food, food.id)}"
      end

      private

      def values(food)
        return "no nutritional values" if food.calories.nil?

        macros = [ [ "P", food.protein_g ], [ "C", food.carbs_g ], [ "F", food.fat_g ] ]
          .filter_map { |label, value| "#{label} #{Utils.fmt(value)} g" if value.present? }
        core = [ "#{Utils.fmt(food.calories)} kcal", *macros ].join(", ")
        basis = BASIS[food.serving_kind]
        basis ? "#{basis}: #{core}" : "#{core} (no serving basis set)"
      end
    end
  end
end
