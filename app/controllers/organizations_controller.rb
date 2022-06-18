class OrganizationsController < ApplicationController
  include CheckoutSupport
  include StripeSupport
  after_action :verify_authorized
  skip_before_action :authenticate_user!, raise: false
  before_action :set_organization,
                only: %i[register_collaborators register_collaborator_to_learning_items show upload_collaborators
                         add_budget]

  def new
    authorize :organization, :new?
    redirect_to root_path if current_user
    @organization = Organization.new
    @organization.build_organization_owner
  end

  def create
    @organization = Organization.new(organization_params)
    authorize @organization
    if @organization.save!
      organization_owner = OrganizationOwner.new(
        organization_owner_params.merge(organization_id: @organization.id)
      )
      organization_owner.skip_password_validation = true
      if organization_owner.valid?
        organization_owner.invite!
        @organization.update(
          organization_owner_id: organization_owner.id
        )
        organization_owner.save
      else
        flash[:error] = "Organization owner could not be saved : #{organization_owner.errors.full_messages.join(', ')}"
        redirect_to new_organization_path and return
      end
      flash[:notice] =
        'Thank you for creating an enterprise account, you just need to check your email to finalize the creation of your account and start buying trainings for your team'
      redirect_to products_path and return
    else
      flash[:error] = "organization could not be saved : #{organization.errors.full_messages.join(', ')}" and return
    end
  end

  def show
    authorize @organization
    @import_employees = Collaborator::Import.new
    @valid_credits = @organization.valid_credits
    @product_credit_counts = @valid_credits.group(:product).count
  end

  def register_collaborator_to_learning_items
    authorize @organization
    Organizations::RegisterCollaboratorToLearningItemsService.call(
      organization_id: params[:organization_id],
      organization_manager_id: current_user.id,
      collaborator_id: register_collaborator_to_learning_items_params[:collaborator_id],
      learning_item_global_product_ids: register_collaborator_to_learning_items_params[:learning_item_global_product_ids],
      locale: I18n.locale
    )

    flash[:notice] = I18n.t('organizations_controller.register_collaborator_to_learning_items.notice_message')
    redirect_to organization_path(params[:organization_id])
  end

  def register_collaborators
    authorize @organization
    Organizations::RegisterCollaboratorsToLearningItemService.call(
      organization_id: params[:organization_id],
      organization_manager_id: current_user.id,
      collaborator_ids: register_collaborator_params[:collaborator_ids],
      product_id: register_collaborator_params[:product_id],
      learning_item_global_id: register_collaborator_params[:learning_item_global_id],
      locale: I18n.locale
    )

    flash[:notice] = I18n.t('organizations_controller.register_collaborators_to_learning_item.notice_message')
    redirect_to organization_path(params[:organization_id])
  end

  def index
    authorize :organization, :index?
    @organizations = policy_scope(Organization)
  end

  def upload_collaborators
    @import_collaborators = Collaborator::Import.new collaborator_import_param.merge!(organization_id: @organization.id)
    if @import_collaborators.save
      redirect_to organization_path(@organization),
                  notice: "Imported #{@import_collaborators.imported_count} collaborators"
    else
      redirect_to organization_path(@organization), notice: @import_collaborators.errors.full_messages.join(', ')
    end
  end

  def add_budget
    authorize(@organization)
    redirect_to_stripe_checkout
  end

  private

  def stripe_session
    Stripe.api_key = stripe_platform_secret_key(current_tenant)
    @stripe_session = Stripe::Checkout::Session.create({
                                                         customer: stripe_customer,
                                                         customer_update: {
                                                           name: 'auto',
                                                           address: 'auto'
                                                         },
                                                         billing_address_collection: 'required',
                                                         payment_method_types: ['card'],
                                                         line_items: format_items,
                                                         mode: 'payment',
                                                         success_url: thank_you_url(host: current_tenant.app_host),
                                                         cancel_url: organization_url(params[:organization_id],
                                                                                      host: current_tenant.app_host),
                                                         locale: current_tenant.default_locale,
                                                         submit_type: 'pay',
                                                         payment_intent_data: {
                                                           application_fee_amount: ApplicationFeeCalculator.call(
                                                             current_tenant.shop,
                                                             params[:requested_budget].to_i * 100
                                                           )
                                                         },
                                                         tax_id_collection: {
                                                           enabled: true
                                                         },
                                                         metadata: {
                                                           user_id: current_user.id,
                                                           account_id: current_tenant.id,
                                                           kind: 'budget_addition',
                                                           organization_id: params[:organization_id],
                                                           requested_budget: params[:requested_budget].to_i * 100
                                                         }
                                                       },
                                                       { stripe_account: current_tenant.stripe_account['id'] })
  end

  def stripe_customer
    StripeFindOrCreateCustomerService.new(current_user).perform
  end

  def format_items
    [
      {
        price_data: {
          currency: current_tenant.shop.currency,
          product_data: {
            name: I18n.t(
              'partners.credits_checkout.product_denomination',
              requested_budget: params[:requested_budget].to_i * 100,
              account_name: current_tenant.human_name
            )
          },
          unit_amount: params[:requested_budget].to_i * 100
        },
        quantity: 1
      }
    ]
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
      .require(:register_collaborators)
      .permit(
        :learning_item_global_id,
        :product_id,
        collaborator_ids: []
      )
  end
end
