class ForcedRevokationLinksController < ApplicationController
  before_action :authenticate_user!

  def edit
    @forced_revokation_link = ForcedRevokationLink.find(params[:id])
    authorize @forced_revokation_link
    @potential_registrations_to_revoke = Registration.access_status_granted.where(
      product_id: @forced_revokation_link.product_id,
      organization_id: @forced_revokation_link.organization_id
    )
  end

  def update
    @forced_revokation_link = ForcedRevokationLink.find(params[:id])
    authorize @forced_revokation_link
    if params[:registration_ids].count > @forced_revokation_link.required_revokation_count
      flash[:alert] = I18n.t('flash.forced_revokation_links.update.alert')
      return redirect_to edit_forced_revokation_link_path(@forced_revokation_link)
    end
    registrations_to_revoke_count = Registration.where(id: params[:registration_ids]).count
    revoke_registrations!
    registrations_still_to_revoke_count = registrations_to_revoke_count - @forced_revokation_link.required_revokation_count
    @forced_revokation_link.update(
      required_revokation_count: registrations_still_to_revoke_count,
      status: registrations_still_to_revoke_count.zero? ? :fullfilled : :active
    )
    flash[:notice] = I18n.t('flash.forced_revokation_links.update.notice')
    redirect_to organization_path(@forced_revokation_link.organization_id)
  end

  private

  def revoke_registrations!
    Registration.where(id: params[:registration_ids]).each do |registration|
      registration.revoke_access!(forced_revokation_link: @forced_revokation_link)
    end
  end

  def editable_fields_params
    params.require(:editable_field).permit(:value, :image)
  end
end
