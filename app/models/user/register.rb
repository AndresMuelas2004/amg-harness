class User
  # Creates a user from the sign-up form. Thin today; the seam where sign-up side
  # effects (welcome, defaults) will live. Returns the user, persisted or with errors.
  class Register
    extend Callable

    def initialize(attributes)
      @attributes = attributes
    end

    def call
      User.create(@attributes)
    end
  end
end
