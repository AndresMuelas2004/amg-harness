module LLM
  # Returns the user's chat for a given day, creating it on first use. The agent
  # is a daily chat: one thread per user per calendar day (same "today" as the
  # diary, via Date.current). The model is assigned at call time (Phase 3), not
  # here — a fresh chat carries no model until it first talks.
  class ChatFor
    extend Callable

    def initialize(user, date = Date.current)
      @user = user
      @date = date
    end

    def call
      @user.chats.find_or_create_by!(generated_on: @date)
    end
  end
end
