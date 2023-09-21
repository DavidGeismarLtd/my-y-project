module LearningManagementSystems
  module <%= @lms_name.classify %>
    module DataMappings
      class <%= name.classify %>Service < ApplicationService
        attr_accessor :lms_<%= name.underscore %>

        def initialize(learning_item:)
          self.lms_<%= name.underscore %> = learning_item.lms_data
          super()
        end

        def call
          {
            yunoo_title: lms_<%= name.underscore %>['name']
          }
        end
      end
    end
  end
end