module LLM
  module Tools
    class ListFoods < Base
      description "List the user's food catalog, optionally filtered by name " \
                  "(partial, case-insensitive). Values are the ones entered for " \
                  "each food's serving basis, and that basis is a reference " \
                  "amount: it says nothing about how the food was prepared, and " \
                  "it is not a factor to apply to a diary quantity. Returns food ids."
      param :query, desc: "Optional name filter.", required: false

      def execute(query: nil)
        foods = user.foods.by_name
        return "## Food catalog — empty\n\nNo foods have been created yet." if foods.none?

        if query.present?
          term = "%#{ActiveRecord::Base.sanitize_sql_like(query.to_s.strip.downcase)}%"
          matches = foods.where("LOWER(name) LIKE ?", term)
          return none_matching(query, foods.count) if matches.none?

          return listing("## Food catalog — #{count_of(matches.count)} matching #{query.inspect}", matches)
        end

        listing("## Food catalog — #{count_of(foods.count)}", foods)
      end

      private

      def listing(header, foods)
        [ header, "", *foods.map { |food| "- #{Presenters::Food.line(food)}" } ].join("\n")
      end

      def none_matching(query, total)
        "## Food catalog — 0 foods matching #{query.inspect}\n\n" \
          "No catalog food matches that name. The catalog holds #{count_of(total)} in total."
      end

      def count_of(count)
        "#{count} #{'food'.pluralize(count)}"
      end
    end
  end
end
