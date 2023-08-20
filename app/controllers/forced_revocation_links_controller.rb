class ForcedRevocationLinksController < ApplicationController
  before_action :authenticate_user!

  def edit
    @forced_revocation_link = ForcedRevocationLink.find(params[:id])
    authorize @forced_revocation_link
    @potential_registrations_to_revoke = Registration.access_status_granted.where(
      product_id: @forced_revocation_link.product_id,
      organization_id: @forced_revocation_link.organization_id
    )
  end

  def update
    @forced_revocation_link = ForcedRevocationLink.find(params[:id])
    authorize @forced_revocation_link

    if registration_ids_empty?
      redirect_back_with_alert(I18n.t('flash.forced_revocation_links.update.alert_empty'))
    elsif excess_registration_ids?
      redirect_back_with_alert(I18n.t('flash.forced_revocation_links.update.alert_excess'))
    else
      process_revocation
      flash[:notice] = I18n.t('flash.forced_revocation_links.update.notice')
      redirect_to organization_path(@forced_revocation_link.organization_id)
    end
  end

  private

  def registration_ids_empty?
    params[:registration_ids].blank?
  end

  def excess_registration_ids?
    params[:registration_ids]&.count&.> @forced_revocation_link.required_revocation_count
  end

  def process_revocation
    registrations_to_revoke_count = Registration.where(id: registration_ids).count
    revoke_registrations!
    update_forced_revocation_link(registrations_to_revoke_count)
  end

  def update_forced_revocation_link(registrations_to_revoke_count)
    registrations_still_to_revoke_count = registrations_to_revoke_count - @forced_revocation_link.required_revocation_count
    @forced_revocation_link.update(
      required_revocation_count: registrations_still_to_revoke_count,
      status: registrations_still_to_revoke_count.zero? ? 'fullfilled_by_manager' : 'unfullfilled'
    )
  end

  def registration_ids
    params.require(:registration_ids)
  end

  def redirect_back_with_alert(message)
    flash[:alert] = message
    redirect_to edit_forced_revocation_link_path(@forced_revocation_link)
  end

  def revoke_registrations!
    Registration.where(id: params[:registration_ids]).each do |registration|
      registration.revoke_access!(forced_revocation_link: @forced_revocation_link, rationale: 'willfull_revocation')
    end
  end

  def editable_fields_params
    params.require(:editable_field).permit(:value, :image)
  end
end
