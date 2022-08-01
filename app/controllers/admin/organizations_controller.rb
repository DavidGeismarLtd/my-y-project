module Admin
  class OrganizationsController < Admin::ApplicationController
    def create
      organization_form = OrganizationForm.new(organization_form_params)
      authorize_resource(organization_form.organization)
      if organization_form.save
        redirect_to(
          after_resource_created_path(organization_form.organization),
          notice: translate_with_resource('create.success')
        )
      else
        flash[:error] = organization_form.errors.full_messages.join(', ')
        redirect_to new_admin_organization_path
      end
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

    def organization_form_params
      params
        .require(:organization)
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
end
