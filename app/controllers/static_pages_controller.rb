class StaticPagesController < ApplicationController
  before_action :set_lead, only: [:contact]

  def contact
    # TODO
    # send lead data to CRM
    render json: { status: :success }, status: 200 if request.post?

  end

  def about
  end

  private

  def contact_form_params
    params.permit(
      :first_name,
      :last_name,
      :email,
      :message
    )
  end

  def set_lead
    @lead = Lead.new(contact_form_params)
  end
end
