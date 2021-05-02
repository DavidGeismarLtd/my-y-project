# frozen_string_literal: true

module Admin
  # admin program controller
  class ProgramsController < Admin::ApplicationController
    def update
      requested_resource.assign_attributes(resource_params)
      if requested_resource.save(context: resource_params['publication_status'].to_sym)
        redirect_to(
          [namespace, requested_resource],
          notice: translate_with_resource('update.success')
        )
      else
        render :edit, locals: {
          page: Administrate::Page::Form.new(dashboard, requested_resource)
        }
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
    #
    # def scoped_resource
    #   if current_user.super_admin?
    #     resource_class
    #   else
    #     resource_class.with_less_stuff
    #   end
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
    def valid_action?(name, resource = resource_class)
      %w[new destroy].exclude?(name.to_s) && super
    end

    def import_360
      service = Sync360Service.call
    rescue Learning360::ApiResponseError => e
      if e.message == 'missing_company_id'
        flash[:error] = "Veuillez renseignez vos identifiants d'API 360Learning dans l'onglet configuration globale"
      elsif %w[invalid_company_id invalid_api_key].include?(e.message)
        flash[:error] = "Vos identifiants d'api 360Learning sont invalides"
      end
    rescue StandardError => e
      Sentry.capture_exception(exception)
      flash[:error] = "Une erreur est survenue, veuillez contacter l'équipe technique"
    ensure
      redirect_to admin_programs_path
    end

    # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
    # for more information

    def destroy_image_cover
      image_cover = requested_resource.image_cover
      image_cover.purge
      redirect_back(fallback_location: requested_resource)
    end
  end
end
