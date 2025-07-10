class ToursController < ApplicationController
  before_action :authenticate_user! # Ensure the user is logged in (adjust as per your authentication system)

  def update_step
    current_user.update(onboarding_tour_current_step: params[:step])
    head :ok
  end

  def complete
    current_user.update!(onboarding_tour_completed: true)
    head :ok
  end
end
