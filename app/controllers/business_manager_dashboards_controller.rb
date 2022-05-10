class BusinessManagerDashboardsController < ApplicationController
  def show
    @valid_credits = current_user.valid_credits
    @product_credit_counts = @valid_credits.group(:product).count
  end

  def register_collaborators
    binding.pry
    RegisterCollaboratorsService.call(
      register_collaborator_params
    )
  end

  private

  def register_collaborator_params
    params
      .require(:register_collaborators)
      .permit(
        :learning_item_global_id,
        :product_id
        collaborator_ids: []
      )
  end
end
