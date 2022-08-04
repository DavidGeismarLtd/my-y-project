class OrganizationsController < ApplicationController
  include Organizations::RegisterCollaboratorJobs
  include CheckoutSupport
  after_action :verify_authorized
  helper_method :organization

  def new
    @organization_form = OrganizationForm.new
    authorize :organization, :new?
    redirect_to root_path if current_user
  end

  def create
    @organization_form = OrganizationForm.new(organization_form_params)
    authorize Organization.new
    if @organization_form.save
      redirect_to(
        products_path,
        notice: I18n.t('organizations_controller.create.success_message')
      )
    else
      render :new
    end
  end

  def show
    authorize organization
    @import_employees = Collaborator::Import.new
    @valid_credits = organization.valid_credits
    # @product_credit_counts = Product
    #   .publication_status_published
    #   .left_outer_joins(:organization_credits)
    #   .where(organization_credits: { status: 'valid'})
    #   .group('organization')
    #   binding.pry
    @product_credit_counts = @valid_credits
                             .joins(left_outer_join_product_on_organization_credit)
                             .group(:product).count
  end

  def left_outer_join_product_on_organization_credit
    product_table = Product.arel_table
    Arel::Nodes::OuterJoin.new(
      product_table,
      product_table.create_on(
        product_table[:id].eq(OrganizationCredit.arel_table[:product_id]).and(
          product_table[:publication_status].eq('published')
        )
      )
    )
  end

  def register_collaborator_to_learning_items
    authorize organization
    register_collaborator_to_learning_item_job
    redirect_to(
      organization_path(params[:organization_id]),
      notice: I18n.t('organizations_controller.register_collaborator_to_learning_items.notice_message')
    )
  end

  def register_collaborators_to_learning_item
    authorize organization
    register_collaborators_to_learning_item_job
    redirect_to(
      organization_path(params[:organization_id]),
      notice: I18n.t('organizations_controller.register_collaborators_to_learning_item.notice_message')
    )
  end

  def index
    authorize :organization, :index?
    @organizations = policy_scope(Organization)
  end

  def add_budget
    authorize(organization)
    redirect_to_stripe_checkout
  end

  private

  def stripe_session
    Organizations::CreateStripeCheckoutSessionForBudgetSupplementService.call(
      organization_id: organization.id,
      account: current_tenant,
      user: current_user,
      requested_budget: params[:requested_budget].to_i
    )
  end

  def organization
    organization ||= Organization.find(params[:id] || params[:organization_id])
  end

  def collaborator_import_param
    params.require(:collaborator_import).permit(:file)
  end

  def organization_form_params
    params
      .require(:organization_form)
      .permit(
        :name,
        :phone,
        :learners_count,
        :organization_owner_first_name,
        :organization_owner_last_name,
        :organization_owner_email
      )
  end
end
