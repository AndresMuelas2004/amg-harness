class TrainingProfilesController < ApplicationController
  before_action :set_training_profile

  def edit
  end

  def update
    @training_profile.update(training_profile_params)
    respond_to do |format|
      # JS off submits the fallback button → a normal navigation with a flash.
      format.html { redirect_to edit_training_profile_path, notice: t(".saved") }
      # The autosave controller submits over Turbo → persist quietly, no navigation.
      format.turbo_stream { head :no_content }
    end
  end

  private
    # One profile per user; build it lazily so the edit screen works before the
    # user has ever saved one. Ownership stays through Current.user.
    def set_training_profile
      @training_profile = Current.user.training_profile || Current.user.build_training_profile
    end

    # Notes only: the detailed blocks save on their own, through
    # TrainingBlocksController.
    def training_profile_params
      params.require(:training_profile).permit(:notes)
    end
end
