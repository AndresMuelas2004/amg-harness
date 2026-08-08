class User
  # Create-or-link from a Google OmniAuth callback (see requirements-v1.md §5):
  #   1. known identity (provider + uid) -> its user (returning)
  #   2. email matches an existing user -> link the identity to it
  #   3. otherwise -> create the user with the identity
  # Returns the user, persisted or (on invalid data, e.g. missing email) not.
  class FromGoogle
    extend Callable

    PROVIDER = "google_oauth2".freeze

    def initialize(auth)
      @uid = auth.uid.to_s
      @email = auth.info.email.to_s.strip.downcase
    end

    def call
      identity = Identity.find_by(provider: PROVIDER, uid: @uid)
      return identity.user if identity

      user = User.find_by(email_address: @email) || User.new(email_address: @email)
      user.identities.build(provider: PROVIDER, uid: @uid)
      user.save
      user
    end
  end
end
