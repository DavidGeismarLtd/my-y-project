module Admin
  class LearningItemsController < Admin::ApplicationController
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

    # def valid_action?(name, resource = resource_class)
    #   %w[edit].exclude?(name.to_s) && super
    # end

    def data_json
      learning_item = GlobalID::Locator.locate(params[:learning_item_global_id])
      authorize learning_item, :show?
      render json: data_mapping_for(learning_item)
    end

    private

    def data_mapping_for(learning_item)
      case learning_item.class.to_s
      when 'ThreeSixtyLearning::Program'
        LearningManagementSystems::ThreeSixtyLearning::DataMappings::ProgramService.call(learning_item:)
      when 'ThreeSixtyLearning::Path'
        LearningManagementSystems::ThreeSixtyLearning::DataMappings::PathService.call(learning_item:)
      when 'ThreeSixtyLearning::Group'
        LearningManagementSystems::ThreeSixtyLearning::DataMappings::GroupService.call(learning_item:)
      when 'Moodle::Course'
        LearningManagementSystems::Moodle::DataMappings::CourseService.call(learning_item:)
      when 'RiseUp::Training'
        LearningManagementSystems::RiseUp::DataMappings::TrainingService.call(learning_item:)
      when 'RiseUp::Group'
        LearningManagementSystems::RiseUp::DataMappings::GroupService.call(learning_item:)
      end
    end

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
