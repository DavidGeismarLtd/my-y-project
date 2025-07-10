class OrganizationsUsersController < ApplicationController
  def destroy
    authorize organization_user
    if organization_user.destroy
      flash[:success] = I18n.t('collaborators.remove_collaborator_from_organization.success')
    else
      flash[:error] =  I18n.t('collaborators.remove_collaborator_from_organization.error')
    end
    redirect_to organization_path(organization)
  end

  private

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end

  def organization_user
    @organization_user ||= OrganizationsUser.find_by(
      organization_id: organization.id,
      user_id: params[:id]
    )
  end
end
