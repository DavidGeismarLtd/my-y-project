class OrganizationsController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  def new
    @organization = Organization.new
    @organization.build_organization_owner
  end

  def create
    @organiation = Organization.new(organization_params)
    binding.pry
  end

  def show
    @valid_credits = current_user.valid_credits
    @product_credit_counts = @valid_credits.group(:product).count
  end

  def register_collaborators
    RegisterCollaboratorsService.call(
      register_collaborator_params
    )
  end

  private

  def organization_params
    params
      .require(:organization)
      .permit(
        :name,
        :phone,
        :learners_count,
        organization_owner_attributes: %i[first_name last_name email]
      )
  end

  def register_collaborator_params
    params
      .require(:register_collaborators)
      .permit(
        :learning_item_global_id,
        :product_id,
        collaborator_ids: []
      )
  end
end
