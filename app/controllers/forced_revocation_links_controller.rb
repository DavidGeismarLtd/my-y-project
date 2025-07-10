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
    @forced_revocation_link = ForcedRevocationLink.find(forced_revocation_params[:id])
    authorize @forced_revocation_link

    if registration_ids_empty?
      redirect_back_with_alert(I18n.t('flash.forced_revocation_links.update.alert_empty'))
    elsif excess_registration_ids?
      redirect_back_with_alert(I18n.t('flash.forced_revocation_links.update.alert_excess'))
    else
      process_revocation
      if @forced_revocation_link.status == 'fullfilled_by_manager'
        flash[:success] = I18n.t('flash.forced_revocation_links.update.revocation_complete')
      else
        flash[:notice] =
          I18n.t('flash.forced_revocation_links.update.revocation_incomplete',
                 count: @forced_revocation_link.reload.required_revocation_count)
      end
      redirect_to organization_path(@forced_revocation_link.organization_id)
    end
  end

  private

  def registration_ids_empty?
    registration_ids.blank?
  end

  def excess_registration_ids?
    registration_ids&.count&.> @forced_revocation_link.required_revocation_count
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

  def forced_revocation_params
    params.require(:forced_revocation_link).permit(:id, registrations: [])
  end

  def registration_ids
    forced_revocation_params[:registrations]
  end

  def redirect_back_with_alert(message)
    flash[:alert] = message
    redirect_to edit_forced_revocation_link_path(@forced_revocation_link)
  end

  def revoke_registrations!
    registrations_to_revoke.find_each(&method(:revoke_registration))
  end

  def revoke_registration(registration)
    registration.revoke_access!(
      forced_revocation_link: @forced_revocation_link, rationale: 'willfull_revocation'
    )
  end

  def registrations_to_revoke
    @registrations_to_revoke ||= Registration.where(id: registration_ids)
  end

  def editable_fields_params
    params.require(:editable_field).permit(:value, :image)
  end
end
