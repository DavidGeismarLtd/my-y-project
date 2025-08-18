class OrganizationsController < ApplicationController
  include DatalayerSupport
  include Organizations::RegisterCollaboratorJobs
  include Organizations::ProductSupport
  include CheckoutSupport
  include ModalSupport
  skip_for_modal_methods(%i[sessionable_sessions_details])
  skip_before_action :authenticate_user!, only: %i[new create]
  after_action :verify_authorized
  helper_method(
    :organization,
    :page, :editables
  )

  def new
    @organization_form = OrganizationForm.new
    authorize :organization, :new?
    redirect_to root_path if current_user && !current_user&.admin?
     ensure_custom_fields_for_form!(@organization_form)  # 👈 build for initial render
    fetch_maglev_dummy_page(path: 'new-organization') if maglev_site_enabled?
  end

  def create
    @organization_form = OrganizationForm.new(organization_form_params, 'create_organization_owner')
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

      # 👇 Rebuild any missing CFVs so the form can render them again
      ensure_custom_fields_for_form!(@organization_form)
      
      fetch_maglev_dummy_page(path: 'new-organization') if maglev_site_enabled?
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
    @button_type = params[:button_type]
    @show_enroll_button = params[:show_enroll_button]
    @form = params[:form]
    @product = Product.find(params[:product_id])
    @available_sessions = @product.available_sessions
    render layout: false
  end

  private

  def ensure_custom_fields_for_form!(form)
    org = form.organization
    # Preload definitions for the helper to avoid N+1
    org.custom_field_values.includes(:custom_field_definition)
    build_custom_field_values!(org)
  end

  # Build a CFV for each definition that applies to Organization and doesn't have a value yet
  def build_custom_field_values!(org)
    defs = Yunoo::CustomFieldDefinition.where(entity_type: "organization")

    existing_def_ids = org.custom_field_values.map(&:custom_field_definition_id).compact
    defs.where.not(id: existing_def_ids).each do |definition|
      org.custom_field_values.build(
        custom_field_definition: definition
        # account_id: org.account_id || current_tenant&.id  # add if you need it explicitly
      )
    end
  end

  def notify_tenant!
    AccountNotificationsMailer.with(
      organization_owner: @organization_form.organization_owner
    ).new_organization.deliver_later
  end

  def stripe_session
    Organizations::CreateStripeCheckoutSessionForBudgetSupplementService.call(
      organization:,
      user: current_user,
      account: current_tenant,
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
        :password,
        custom_field_values_attributes: %i[id value custom_field_definition_id _destroy]
      )
  end
end
