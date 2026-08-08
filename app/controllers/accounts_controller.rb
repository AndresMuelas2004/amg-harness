class AccountsController < ApplicationController
  # Strong confirmation: the account is only deleted when the user retypes
  # their exact email address.
  def destroy
    if params[:email_address].to_s.strip == Current.user.email_address
      Account::Delete.call(Current.user)
      terminate_session
      redirect_to new_registration_path, notice: t(".deleted")
    else
      redirect_to settings_path, alert: t(".mismatch")
    end
  end
end
