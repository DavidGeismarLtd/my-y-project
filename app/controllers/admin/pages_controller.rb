# frozen_string_literal: true

module Admin
  # Admin controller for user
  class PagesController < Admin::ApplicationController
    before_action :setup_redirection, only: [:show]
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.

    # def create
    #   resource = resource_class.new(resource_params)
    #   authorize_resource(resource)
    #   if resource.valid?(:create_via_admin_dashboard) # validate email and max_num_admins
    #     invite(resource)
    #   else
    #     render :new, locals: {
    #       page: Administrate::Page::Form.new(dashboard, resource)
    #     }
    #   end
    # end
    #
    # def invite(resource)
    #   Administrator.invite!(resource_params)
    #   redirect_to(
    #     [namespace, resource],
    #     notice: translate_with_resource('create.success')
    #   )
    # end

    # def update
    #   super
    #   send_foo_updated_email(requested_resource)
    # end
    #
    # def valid_action?(name, resource = resource_class)
    #   %w[new destroy].exclude?(name.to_s) && super
    # end

    # Override this method to specify custom lookup behavior.
    # This will be used to set the resource for the `show`, `edit`, and `update`
    # actions.
    #
    # excluding generic fields for footer header...
    def scoped_resource
      resource_class.default_scoped.where.not(name: 'all')
    end

    # The result of this lookup will be available as `requested_resource`

    # Override this if you have certain roles that require a subset
    # this will be used to set the records shown on the `index` action.

    # # WIP
    # def polymorphic_path(array, opts = {})
    #   puts "array #{array.size}"
    #   puts array
    #   puts "opts #{opts}"
    #
    #   _namespace = array.first
    #   resource = array.last
    #
    #   admin_user_path(resource)
    # end
    # Override `resource_params` if you want to transform the submitted
    # data before it's persisted. For example, the following would turn all
    # empty values into nil values. It uses other APIs such as `resource_class`
    # and `dashboard`:
    #
    # def resource_params
    #   params.require(resource_class.model_name.param_key).
    #     permit(dashboard.permitted_attributes).
    #     transform_values { |value| value == "" ? nil : value }
    # end

    # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
    # for more information
    def setup_redirection
      params[:after_action_redirect] = admin_page_path(id: params[:id], translation_locale: params[:translation_locale])
    end
  end
end
