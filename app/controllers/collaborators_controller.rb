class CollaboratorsController < ApplicationController
  def create
    collaborator = Collaborator.new(collaborator_params)
    collaborator.organization_id = params[:organization_id]
    collaborator.lms_email = collaborator_params[:email]
    collaborator.password = 'random'
    if collaborator.save
      flash[:success] = 'Collaborator successfully added'
    else
      flash[:error] = "Could not save collaborator #{collaborator.errors.full_messages.join(', ')}"
    end
    redirect_to organization_path(current_user.organization)
  end

  private

  def collaborator_params
    params.require(:collaborator)
          .permit(
            :first_name,
            :last_name,
            :email
          )
  end
end
