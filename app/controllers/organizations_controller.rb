class OrganizationsController < ApplicationController
  include Organizations::RegisterCollaboratorJobs
  include CheckoutSupport
  after_action :verify_authorized
  helper_method :organization, :product_credit_counts, :page, :editables

  def new
    @organization_form = OrganizationForm.new
    authorize :organization, :new?
    redirect_to root_path if current_user && !current_user&.admin?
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

  def editables
    @editables ||=
      EditableFieldsCollection.new(
        value: editable_fields
      )
  end

  def editable_fields
    @editable_fields ||= page
                         .editable_fields
                         .where.not(kind: %w[background_image image])
  end

  def page
    @page ||= Page.find_by(name: "organization_#{params[:action]}")
  end

  def show
    authorize organization
    @import_employees = Collaborator::Import.new
    @valid_credits = organization.valid_credits
    # Product
    #   .left_joins(:organization_credits)
    #   .where(
    #     organization_credits: {
    #       id: @organization.valid_credits.select(:id)
    #     }
    #   ).or(
    #     Product
    #       .left_joins(:organization_credits)
    #       .where(
    #         organization_credits: {
    #           id: nil
    #         }
    #       )
    #     ).group(:id).count
    # @product_credit_counts = Product
    #   .publication_status_published
    #   .left_outer_joins(:organization_credits)
    #   .where(organization_credits: { status: 'valid'})
    #   .group('organization')
    #   binding.pry

    # @product_credit_counts =
    # @product_credit_counts = @valid_credits
    #                          .joins(left_outer_join_product_on_organization_credit)
    #                          .group(:product).count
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

  def product_credit_counts
    @product_credit_counts ||= Product
                               .includes(:organization_credits)
                               .published_in_at_least_one_language
                               .each_with_object({}) do |product, hash|
      hash[product] = product
                      .organization_credits
                      .where(
                        organization_id: organization.id,
                        status: 'valid'
                      ).count
    end
  end

  def stripe_session
    Organizations::CreateStripeCheckoutSessionForBudgetSupplementService.call(
      organization_id: organization.id,
      account: current_tenant,
      user: current_user,
      requested_budget: params[:requested_budget].to_i
    )
  end

  def organization
    @organization ||= Organization.find(params[:id] || params[:organization_id])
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
        :first_name,
        :last_name,
        :email
      )
  end
end
