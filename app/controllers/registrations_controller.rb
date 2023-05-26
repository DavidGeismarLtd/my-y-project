class RegistrationsController < ApplicationController
  include ModalSupport
  skip_for_modal_methods(%i[statistics])

  def statistics
    @registration = Registration.find(params[:registration_id])
    authorize @registration
    @registration_stats = @registration.get_user_stats
    render partial: "organizations/registrations/stats/#{@registration.learning_item.class.to_s.underscore}",
           layout: false
  end
end
