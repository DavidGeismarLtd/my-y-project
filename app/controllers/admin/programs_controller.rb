# frozen_string_literal: true

module Admin
  # admin program controller
  class ProgramsController < Admin::ApplicationController
    before_action :setup_redirection, only: [:show]
    def update
      Mobility.with_locale @translation_locale do
        # FIXME: assign_attributes creating many to many relation
        # we need to use this hack because
        # bug in rails assign_attributes creates associations before saving !
        # https://github.com/rails/rails/issues/17368
        # when we save afterward we get a validation error for recommended_programs...
        recommended_program_ids_params = { recommended_program_ids: resource_params['recommended_program_ids'] }
        requested_resource.assign_attributes(resource_params.except(:recommended_program_ids))
        if requested_resource.save(
          context: resource_params['publication_status'].to_sym
        ) && requested_resource.update(recommended_program_ids_params)

          redirect_to(
            [namespace, requested_resource],
            notice: translate_with_resource('update.success')
          )
        else
          render :edit, locals: {
            page: Administrate::Page::Form.new(
              dashboard,
              requested_resource
            )
          }
        end
      end
    end

    # Override this method to specify custom lookup behavior.
    # This will be used to set the resource for the `show`, `edit`, and `update`
    # actions.
    #
    def find_resource(param)
      Mobility.with_locale params[:translation_locale] do
        Program.friendly.find(param)
      end
    end

    # The result of this lookup will be available as `requested_resource`

    # Override this if you have certain roles that require a subset
    # this will be used to set the records shown on the `index` action.
    #

    def index
      authorize_resource(resource_class)
      search_term = params[:search].to_s.strip

      resources = scoped_resource
                  .joins(
                    :string_translations
                  ).where(
                    'mobility_string_translations.translatable_type': 'Program',
                    'mobility_string_translations.translatable_type': 'yunoo_title'
                  )
                  .where(
                    ['mobility_string_translations.value LIKE ?', '%BIO%']
                  )

      # resources = params[:search] ? build_request : scoped_resource

      # .or(
      #   scoped_resource.where(
      #     'mobility_string_translations.key': params[:search],
      #     'mobility_string_translation.translatable_type': 'Program'
      #   )
      # )
      # Administrate::Search.new(scoped_resource,
      #                                      dashboard_class,
      #                                      search_term).run
      resources = apply_collection_includes(resources)
      resources = order.apply(resources)
      resources = resources.page(params[:_page]).per(records_per_page)
      page = Administrate::Page::Collection.new(dashboard, order: order)

      render locals: {
        resources: resources,
        search_term: search_term,
        page: page,
        show_search_bar: show_search_bar?
      }
    end

    def scoped_resource
      # Program.all
      Program.includes([
                         { image_cover_attachment: :blob },
                         :account,
                         :image_cover_attachment,
                         :string_translations
                       ]).order_by_publication_status
    end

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
      valid_actions = lms_test_account? ? %w[new] : %w[new destroy]
      valid_actions.exclude?(name.to_s) && super
    end

    def import_360
      global_config = current_tenant.global_config
      if global_config.learning_api_key.blank? || global_config.learning_company_id.blank?
        flash[:error] = I18n.t(
          'admin.programs.import.errors.no_creds'
        )
      else
        ImportLmsResourcesJob.perform_later(
          current_tenant.id
        )
        flash[:alert] = I18n.t('admin.programs.import.wait')
      end
      redirect_to admin_programs_path
    end

    # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
    # for more information

    def destroy_image_cover
      image_cover = requested_resource.image_cover
      image_cover.purge
      flash[:success] = I18n.t(
        'admin.programs.image_cover_purge.success'
      )
      redirect_back(fallback_location: requested_resource)
    end

    def setup_redirection
      params[:after_action_redirect] =
        admin_program_path(id: params[:id], translation_locale: params[:translation_locale])
    end
  end
end
