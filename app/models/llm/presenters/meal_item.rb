module LLM
  module Presenters
    # One diary item as plain facts: quantity only when it was recorded, values
    # or their absence named. The model localizes; the data stays verbatim.
    module MealItem
      extend self

      def line(item)
        facts = []
        facts << "#{Utils.fmt(item.quantity)} #{item.unit}".strip if item.quantity.present?
        facts << values(item)
        "#{item.name} — #{facts.join(' · ')} #{Utils.id_tag(:item, item.id)}"
      end

      private

      def values(item)
        return "no nutritional values" if item.calories.nil?

        macros = [ [ "P", item.protein_g ], [ "C", item.carbs_g ], [ "F", item.fat_g ] ]
          .filter_map { |label, value| "#{label} #{Utils.fmt(value)} g" if value.present? }
        [ "#{Utils.fmt(item.calories)} kcal", *macros ].join(", ")
      end
    end
  end
end
