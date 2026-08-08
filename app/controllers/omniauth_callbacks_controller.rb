class OmniauthCallbacksController < ApplicationController
  allow_unauthenticated_access only: %i[ create failure ]

  def create
    user = User::FromGoogle.call(request.env["omniauth.auth"])

    if user&.persisted?
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: t("auth.google_failure")
    end
  end

  def failure
    redirect_to new_session_path, alert: t("auth.google_failure")
  end
end
