class PartialsController < ApplicationController
  helper_method :future_sessions_with_available_seats, :product
  skip_before_action :verify_authenticity_token
  skip_before_action :authenticate_user!
  layout false

  def sessions_modal
    future_sessions.map do |session|
      session.update(
        full: session.fully_booked_on_lms?
      )
    end
  end

  def future_sessions_with_available_seats
    @future_sessions_with_available_seats ||= future_sessions.map do |session|
      session.update(full: session.fully_booked_on_lms?)
      session unless session.full
    end.compact
  end

  def future_sessions
    @future_sessions ||= program.sessions_with_future_end_date.first(5)
  end

  def program
    @program ||= Program.find(params[:program_id])
  end

  def product
    @product ||= Product.find(params[:product_id]).decorate
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
  end

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end
end
