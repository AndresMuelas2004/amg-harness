class GoalsController < ApplicationController
  # The Home hub's Objetivo selector. A thin attribute update (like the profile):
  # each option posts one of the three enum values; unknown values fail the enum
  # validation and change nothing.
  def update
    if Current.user.update(goal_params)
      redirect_to root_path, notice: t(".saved")
    else
      redirect_to root_path, alert: t(".invalid")
    end
  end

  private
    def goal_params
      params.require(:user).permit(:goal)
    end
end
