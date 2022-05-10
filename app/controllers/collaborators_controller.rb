class CollaboratorsController < ApplicationController
  def create
    collaborator = Collaborator.new(collaborator_params)
    collaborator.business_manager = current_user
    collaborator.password = 'random'
    if collaborator.save
      flash[:success] = 'Collaborator successfully added'
      redirect_to business_manager_dashboard_path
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
