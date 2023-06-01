module Admin
  module ThreeSixtyLearning
    class CoursesController < Admin::ApplicationController
      # Overwrite any of the RESTful controller actions to implement custom behavior
      # For example, you may want to send an email after a foo is updated.
      #
      # def update
      #   super
      #   send_foo_updated_email(requested_resource)
      # end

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

      # def valid_action?(name, resource = resource_class)
      #   %w[destroy new].exclude?(name.to_s) && super
      # end

      def index
        authorize_resource(resource_class)
        search_term = params[:search].to_s.strip
        resources = if search_term.present?
                      scoped_resource_on_search_term(search_term)
                    else
                      scoped_resource
                    end
        resources = apply_collection_includes(resources)
        resources = order.apply(resources)
        resources = resources.page(params[:_page]).per(records_per_page)
        page = Administrate::Page::Collection.new(dashboard, order:)

        render locals: {
          resources:,
          search_term:,
          page:,
          show_search_bar: show_search_bar?
        }
      end

      def scoped_resource_on_search_term(search_term)
        scoped_resource
          .joins(
            :string_translations
          ).where(
            'mobility_string_translations.translatable_type': 'ThreeSixtyLearning::Course',
            'mobility_string_translations.key': 'yunoo_title'
          )
          .where(
            ['mobility_string_translations.value ILIKE ?', "%#{search_term}%"]
          ).distinct
      end

      def show_search_bar?
        true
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
      # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
      # for more information
    end
  end
end
