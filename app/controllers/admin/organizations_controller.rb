module Admin
  class OrganizationsController < Admin::ApplicationController
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.
    #
    # def update
    #   super
    #   send_foo_updated_email(requested_resource)
    # end
    resource = resource_class.new(resource_params)
      authorize_resource(resource)

      if resource.save
        redirect_to(
          after_resource_created_path(resource),
          notice: translate_with_resource("create.success"),
        )
      else
        render :new, locals: {
          page: Administrate::Page::Form.new(dashboard, resource),
        }, status: :unprocessable_entity
      end
    def create
      @organization = Organization.new(organization_params)
      @organization_owner = OrganizationOwner.new(organization_owner_params)
      authorize @organization
      Organizations::CreateOrganizationService.call(
        organization: @organization,
        organization_owner: @organization_owner
      )
      redirect_to(
        after_resource_created_path(@organization),
        notice: translate_with_resource("create.success"),
      )
    rescue ActiveRecord::RecordNotUnique => e
      if e.message.include?('index_users_on_email_and_account_id')
        flash[:error] = 'This email is already taken'
        redirect_to(new_organization_path)
      end
    rescue StandardError => e
      raise e unless @organization_owner.errors.present? || @organization.errors.present?

      flash[:error] = handle_flash_error_create_message
      render :new, locals: {
        page: Administrate::Page::Form.new(dashboard, @organization),
      }, status: :unprocessable_entity
    end

    # Override this method to specify custom lookup behavior.
    # This will be used to set the resource for the `show`, `edit`, and `update`
    # actions.
    #
    # def find_resource(param)
    #   Foo.find_by!(slug: param)
    # end

    # The result of this lookup will be available as `requested_resource`

    # Override this if you have certain roles that require a subset
    # this will be used to set the records shown on the `index` action.

    def valid_action?(name, resource = resource_class)
      %w[].exclude?(name.to_s) && super
    end

    def setup_redirection
      params[:after_action_redirect] = admin_organization_path(
        id: params[:id],
        translation_locale: params[:translation_locale]
      )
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
  end
end
