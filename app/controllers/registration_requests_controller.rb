# app/controllers/registration_requests_controller.rb
class RegistrationRequestsController < ApplicationController
  include IdentifyUserSupport

  def new
    if current_user&.admin?
      flash[:error] = "Administrators can't request registrations"
      return redirect_to root_path
    end
    @product = Product.find(params[:product_id]) if params[:product_id].present?
    @registration_request = RegistrationRequest.new
    @registration_request.line_items = [LineItem.new(product: @product)] if @product
    authorize @registration_request
    @billing_detail = current_billable&.billing_detail
  end

  def create
    @registration_request = RegistrationRequest.new(registration_request_params)
    @registration_request.user = current_user
    @registration_request.billable = current_billable
    authorize @registration_request

    if @registration_request.save
      RegistrationRequestMailer.with(registration_request: @registration_request).request_created_notify_admin.deliver_later
      RegistrationRequestMailer.with(registration_request: @registration_request).request_created_notify_requester.deliver_later
      redirect_to thank_you_path(registration_request_id: @registration_request.id)
    else
      @billing_detail = current_billable.billing_detail
      render :new
    end
  end

  private

  def checkout_type
    'direct'
  end

  def checkout_mode
    'registration_request'
  end

  def registration_request_params
    params.require(:registration_request).permit(
      :account_id,
      :user_id,
      :billable_kind,
      :documents,
      data: {},  # This allows any key within `data` if `data` is already a Parameters object
      line_items_attributes: %i[id _destroy product_id quantity],
      line_items: %i[id _destroy product_id quantity]
    )
  end
end
