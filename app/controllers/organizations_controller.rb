class OrganizationsController < ApplicationController
  include DatalayerSupport
  include Organizations::RegisterCollaboratorJobs
  include Organizations::ProductSupport
  include CheckoutSupport
  skip_before_action :authenticate_user!, only: %i[new create]
  skip_before_action(*SKIP_BEFORE_FILTERS_MODAL,
                     only: %i[collaborator_registrations_modal sessionable_sessions_details registration_details])
  after_action :verify_authorized
  helper_method(
    :organization,
    :page, :editables
  )

  def new
    @organization_form = OrganizationForm.new
    authorize :organization, :new?
    redirect_to root_path if current_user && !current_user&.admin?
  end

  def create
    @organization_form = OrganizationForm.new(organization_form_params)
    authorize Organization.new
    if @organization_form.save
      notify_tenant!
      sign_in @organization_form.organization_owner
      flash[:notice] = I18n.t('organizations_controller.create.success_message')
      redirect_to(
        after_sign_in_path_for(
          @organization_form.organization_owner
        )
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
    @page ||= Page.find_by(name: 'organization_new')
  end

  def show
    authorize organization
    @import_employees = Collaborator::Import.new
    @valid_credits = organization.valid_credits
  end

  def add_budget
    authorize organization
    redirect_to_stripe_checkout
  end

  def sessionable_sessions_details
    authorize organization
    # a learning_item that responds to the sessions interface
    @sessionable = GlobalID::Locator.locate(params[:learning_item_global_id])
    @available_sessions = @sessionable.available_sessions
    @button_type = params[:button_type]
    @show_enroll_button = params[:show_enroll_button]
    @form = params[:form]
    @product = Product.find(params[:product_id])
    render layout: false
  end

  def collaborator_registrations_modal
    authorize organization
    @collaborator = User.find(params[:collaborator_id])
    @registrations = Registration.where(
      user_id: @collaborator.id,
      organization_id: params[:organization_id]
    )
    render layout: false
  end

  def registration_details
    @registration = Registration.find(params[:registration_id])
    authorize @registration
    @user_stats = @registration.get_user_stats
    render layout: false
  end

  private

  def notify_tenant!
    AccountNotificationsMailer.with(
      organization_owner: @organization_form.organization_owner
    ).new_organization.deliver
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
    @organization ||= Organization.includes(
      users: :registrations
    ).find(params[:id] || params[:organization_id])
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
        :email,
        :password
      )
  end
end
