class DietaryProfilesController < ApplicationController
  before_action :set_dietary_profile

  def edit
  end

  def update
    if @dietary_profile.update(dietary_profile_params)
      redirect_to foods_path, notice: t(".saved")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    # One profile per user; build it lazily so the edit screen works before the
    # user has ever saved one. Ownership stays through Current.user.
    def set_dietary_profile
      @dietary_profile = Current.user.dietary_profile || Current.user.build_dietary_profile
    end

    def dietary_profile_params
      params.require(:dietary_profile).permit(:taste_notes, :allergens_other, :health_notes, allergens: [])
    end
end
