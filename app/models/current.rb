class Current < ActiveSupport::CurrentAttributes
  attribute :session, :user

  # In a request the session is set and the user derives from it. Background jobs
  # (e.g. the agent) have no session, so they set `user` directly. Reading prefers
  # an explicitly set user, then the session's — so code scopes through
  # `Current.user` identically in both contexts.
  def user
    attributes[:user] || session&.user
  end
end
