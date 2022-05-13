class CollaboratorsController < ApplicationController
  def create
    collaborator = Collaborator.new(collaborator_params)
    collaborator.organization_id = params[:organization_id]
    collaborator.password = 'random'
    if collaborator.save!
      flash[:success] = 'Collaborator successfully added'
      redirect_to organization_path(current_user.organization)
    end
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
