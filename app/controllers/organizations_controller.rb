class OrganizationsController < ApplicationController
  include CheckoutSupport
  after_action :verify_authorized
  before_action :set_organization,
                only: %i[register_collaborators_to_learning_item register_collaborator_to_learning_items show upload_collaborators
                         add_budget]

  def new
    authorize :organization, :new?
    redirect_to root_path if current_user
    @organization = Organization.new
    @organization.build_organization_owner
  end

  def create
    @organization = Organization.new(organization_params)
    @organization_owner = OrganizationOwner.new
    authorize @organization
    setup_new_organization!
    redirect_to(
      products_path,
      notice: I18n.t('organizations_controller.create.success_message')
    )
  rescue ActiveRecord::RecordNotUnique => e
    if e.message.include?('index_users_on_email_and_account_id')
      flash[:error] = 'This email is already taken'
      redirect_to(new_organization_path)
    end
  rescue StandardError => e
    raise e unless @organization_owner.errors.present? || @organization.errors.present?

    flash[:error] = handle_flash_error_create_message
    redirect_to(new_organization_path)
  end

  def show
    authorize @organization
    @import_employees = Collaborator::Import.new
    @valid_credits = @organization.valid_credits
    @product_credit_counts = @valid_credits.group(:product).count
  end

  def register_collaborator_to_learning_items
    authorize @organization
    Organizations::RegisterCollaboratorToLearningItemsJob.perform_later(
      params[:organization_id],
      current_user.id,
      register_collaborator_to_learning_items_params[:collaborator_id],
      register_collaborator_to_learning_items_params[:learning_item_global_product_ids]
    )

    redirect_to(
      organization_path(params[:organization_id]),
      notice: I18n.t('organizations_controller.register_collaborator_to_learning_items.notice_message')
    )
  end

  def register_collaborators_to_learning_item
    authorize @organization
    Organizations::RegisterCollaboratorsToLearningItemJob.perform_later(
      params[:organization_id],
      current_user.id,
      register_collaborator_params[:collaborator_ids],
      register_collaborator_params[:product_id],
      register_collaborator_params[:learning_item_global_id]
    )

    redirect_to(
      organization_path(params[:organization_id]),
      notice: I18n.t('organizations_controller.register_collaborators_to_learning_item.notice_message')
    )
  end

  def index
    authorize :organization, :index?
    @organizations = policy_scope(Organization)
  end

  def upload_collaborators
    authorize @organization
    import_job = current_user.import_jobs.build(
      csv_file: collaborator_import_param[:file],
      organization: @organization
    )

    if import_job.save
      Organizations::CsvCollaboratorsImportJob.perform_later(
        import_job.id,
        @organization.id
      )
      redirect_to(
        organization_path(@organization),
        success: I18n.t('organizations_controller.upload_collaborators.success_message')
      )
    else
      redirect_to(
        organization_path(@organization),
        error: I18n.t(
          'organizations_controller.upload_collaborators.error_message',
          errors: import_job.errors.full_messages.join(', ')
        )
      )
    end
  end

  def add_budget
    authorize(@organization)
    redirect_to_stripe_checkout
  end

  private

  def handle_flash_error_create_message
    I18n.t(
      'organizations_controller.create.error_message',
      errors: handle_errors_create
    )
  end

  def handle_errors_create
    return @organization_owner.errors.full_messages.join(', ') if @organization_owner.errors.present?

    return @organization.errors.full_messages.join(', ') if @organization.errors.present?
  end

  def setup_new_organization!
    ActiveRecord::Base.transaction do
      @organization.save!
      @organization_owner = OrganizationOwner.new(
        organization_owner_params.merge(organization_id: @organization.id)
      )
      @organization_owner.skip_password_validation = true
      @organization_owner.invite!
      @organization.update!(
        organization_owner_id: @organization_owner.id
      )
    end
  end

  def stripe_session
    Organizations::CreateStripeCheckoutSessionForBudgetSupplementService.call(
      organization_id: @organization.id,
      account: current_tenant,
      user: current_user,
      requested_budget: params[:requested_budget].to_i
    )
  end

  def set_organization
    @organization ||= Organization.find(params[:id] || params[:organization_id])
  end

  def collaborator_import_param
    params.require(:collaborator_import).permit(:file)
  end

  def organization_organization_owner_params
    params
      .require(:organization)
      .permit(
        :name,
        :phone,
        :learners_count,
        organization_owner_attributes: %i[first_name last_name email]
      )
  end

  def organization_params
    organization_organization_owner_params.except(:organization_owner_attributes)
  end

  def organization_owner_params
    organization_organization_owner_params.extract!(:organization_owner_attributes)[:organization_owner_attributes]
  end

  def register_collaborator_to_learning_items_params
    params
      .require(:register_collaborator_to_learning_items)
      .permit(
        :collaborator_id,
        learning_item_global_product_ids: []
      )
  end

  def register_collaborator_params
    params
      .require(:register_collaborators_to_learning_item)
      .permit(
        :learning_item_global_id,
        :product_id,
        collaborator_ids: []
      )
  end
end
