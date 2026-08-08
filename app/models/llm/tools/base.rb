module LLM
  module Tools
    # Base for the agent's tools. Each tool is a thin adapter over the user's own
    # data — it acts through `Current.user` exactly like a controller does, so the
    # same ownership scoping holds whether the call comes from the in-app chat or
    # (later) an external agent over MCP.
    class Base < RubyLLM::Tool
      # A clean, namespace-free tool name (LLM::Tools::LogMeal -> "log_meal").
      def name
        self.class.name.demodulize.underscore
      end

      private

      def user
        Current.user
      end

      # Blank means today; a malformed date is an error the model must hear
      # about, never a silent fallback that reads or writes the wrong day.
      def parse_date(value)
        return Date.current if value.blank?

        Date.iso8601(value.to_s)
      rescue ArgumentError, TypeError
        nil
      end

      def invalid_date(value)
        "Error: invalid date #{value.inspect} — expected YYYY-MM-DD. Nothing was read or written."
      end

      # Lookups are always scoped through the user; a foreign or stale id is
      # simply "not found", and the error says where fresh ids come from.

      def find_entry(entry_id)
        user.meal_entries.find_by(id: entry_id)
      end

      def entry_not_found(entry_id)
        "Error: no diary entry with entry_id #{entry_id} — get current ids from list_day."
      end

      def find_item(item_id)
        ::MealItem.joins(:meal_entry).where(meal_entries: { user_id: user.id }).find_by(id: item_id)
      end

      def item_not_found(item_id)
        "Error: no diary item with item_id #{item_id} — get current ids from list_day."
      end

      def find_food(food_id)
        user.foods.find_by(id: food_id)
      end

      def food_not_found(food_id)
        "Error: no catalog food with food_id #{food_id} — get current ids from list_foods."
      end
    end
  end
end
