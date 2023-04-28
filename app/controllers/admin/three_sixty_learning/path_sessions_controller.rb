module Admin
  module ThreeSixtyLearning
    class PathSessionsController < Admin::ApplicationController
      # Overwrite any of the RESTful controller actions to implement custom behavior
      # For example, you may want to send an email after a foo is updated.
      #
      def update
        requested_resource.current_locale_to_validate = params[:translation_locale] if params[:translation_locale]
        super
      end

      # Override this method to specify custom lookup behavior.
      # This will be used to set the resource for the `show`, `edit`, and `update`
      # actions.
      #
      # def find_resource(param)
      #   Foo.find_by!(slug: param)
      # end
      def show_search_bar?
        true
      end

      # def index
      #   authorize_resource(resource_class)
      #   search_term = params[:search].to_s.strip
      #   resources = scoped_resource
      #   resources = filtered_sessions(search_term) if search_term.present?
      #   resources = apply_collection_includes(resources)
      #   resources = order.apply(resources)
      #   resources = resources
      #               .page(params[:_page])
      #               .per(records_per_page)
      #   page = Administrate::Page::Collection.new(
      #     dashboard,
      #     order: order
      #   )
      #
      #   render locals: {
      #     resources: resources,
      #     search_term: search_term,
      #     page: page,
      #     show_search_bar: show_search_bar?
      #   }
      # end
      #
      # def filtered_sessions(search_term)
      #   Session
      #     .includes(:program)
      #     .future_end_date
      #     .joins(:program)
      #     .where(
      #       'programs.lms_title ilike ?',
      #       "%#{search_term}%"
      #     ).order(:program_id)
      #     .order(
      #       "sessions.lms_data ->'startDate'"
      #     )
      # end
      #
      # def scoped_resource
      #   resource_class
      #     .includes([:program])
      #     .future_end_date
      #     .order(:program_id)
      #     .order("lms_data ->'startDate'".arel_sql)
      # end

      # def valid_action?(name, resource = resource_class)
      #   %w[new destroy].exclude?(name.to_s) && super
      # end

      # The result of this lookup will be available as `requested_resource`

      # Override this if you have certain roles that require a subset
      # this will be used to set the records shown on the `index` action.
      #

      # Override `resource_params` if you want to transform the submitted
      # data before it's persisted. For example, the following would turn all
      # empty values into nil values. It uses other APIs such as `resource_class`
      # and `dashboard`:
      #
      # def resource_params
      #   params.require(resource_class.model_name.param_key).
      #     permit(dashboard.permitted_attributes)
      # end

      # def valid_action?(name, resource = resource_class)
      #   %w[edit].exclude?(name.to_s) && super
      # end

      # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
      # for more information
    end
  end
end
