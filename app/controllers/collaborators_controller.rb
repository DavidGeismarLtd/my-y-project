class CollaboratorsController < ApplicationController
  def create
    ActiveRecord::Base.transaction do
      collaborator.save!
      organization.collaborators << collaborator
      organization.save!
    end
    flash[:success] = 'Collaborator successfully added'
  rescue StandardError
    flash[:error] = 'Could not save collaborator'
  ensure
    redirect_to organization_path(current_user.organization)
  end

  private

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end

  def collaborator
    return @collaborator if @collaborator

    @collaborator = Collaborator.find_by(email: collaborator_params[:email])

    return if @collaborator

    @collaborator = Collaborator.new(collaborator_params)

    @collaborator.lms_email = collaborator_params[:email]
    @collaborator.password = 'random'

    @collaborator
  end

  def collaborator_params
    params.require(:collaborator)
          .permit(
            :first_name,
            :last_name,
            :email
          )
  end
end
