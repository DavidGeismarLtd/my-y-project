# frozen_string_literal: true

module Admin
  module ThreeSixtyLearning
    # admin program controller
    class ProgramsController < Admin::ApplicationController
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
      #     permit(dashboard.permitted_attributes).
      #     transform_values { |value| value == "" ? nil : value }
      # end
      # def valid_action?(name, resource = resource_class)
      #   valid_actions = lms_test_account? ? %w[new] : %w[new destroy]
      #   valid_actions.exclude?(name.to_s) && super
      # end
    end
  end
end
