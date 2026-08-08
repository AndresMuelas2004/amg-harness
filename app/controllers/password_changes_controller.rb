class PasswordChangesController < ApplicationController
  # Google-only accounts have no password_digest to change.
  before_action :ensure_password_account

  def edit
  end

  def update
    if Current.user.authenticate(password_change_params[:current_password])
      if Current.user.update(password_change_params.except(:current_password))
        redirect_to settings_path, notice: t(".saved")
      else
        render :edit, status: :unprocessable_entity
      end
    else
      Current.user.errors.add(:current_password, t(".wrong_current_password"))
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def ensure_password_account
      redirect_to settings_path unless Current.user.password_digest.present?
    end

    def password_change_params
      params.require(:user).permit(:current_password, :password, :password_confirmation)
    end
end
