module LLM
  module Tools
    class RemoveItem < Base
      description "Remove one item from a diary entry — the entry itself stays. " \
                  "Diary scope only: the food of the same name stays in the catalog, " \
                  "so finding a match here does not settle a request that could have " \
                  "meant either surface. Irreversible. Get item ids from list_day."
      param :item_id, type: :integer, desc: "The item to remove, from list_day."

      def execute(item_id:)
        item = find_item(item_id)
        return item_not_found(item_id) unless item

        entry = item.meal_entry
        item.destroy!
        remaining = entry.meal_items.count

        [ "REMOVED — #{item.name.inspect} from #{entry.title.inspect} " \
          "#{Presenters::Utils.id_tag(:entry, entry.id)} on #{entry.eaten_at.to_date}",
          remaining.zero? ? "The entry is now empty — no items, no nutritional values." :
                            "The entry keeps #{remaining} item(s)." ].join("\n")
      end
    end
  end
end
