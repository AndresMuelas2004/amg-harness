# Deletes a user's account. `User`'s `dependent: :destroy` associations already
# cascade (foods, meal_entries, sessions, identities, chats + their blobs); this
# operation is the seam that will later be exposed as an agent tool.
module Account
  class Delete
    extend Callable

    def initialize(user)
      @user = user
    end

    def call
      @user.destroy
    end
  end
end
