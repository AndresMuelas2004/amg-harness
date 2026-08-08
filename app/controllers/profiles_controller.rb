class ProfilesController < ApplicationController
  def show
  end

  def update
    if Current.user.update(profile_params)
      redirect_to profile_path, notice: t(".saved")
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def profile_params
      params.require(:user).permit(
        :name, :sex, :date_of_birth, :height_cm, :weight_kg
      )
    end
end
