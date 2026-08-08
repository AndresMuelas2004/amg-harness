class SettingsController < ApplicationController
  def show
  end

  def update
    if Current.user.update(settings_params)
      redirect_to settings_path, notice: t(".saved")
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def settings_params
      params.require(:user).permit(:language)
    end
end
