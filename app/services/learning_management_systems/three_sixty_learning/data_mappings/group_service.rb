module LearningManagementSystems
  module ThreeSixtyLearning
    module DataMappings
      class GroupService < ApplicationService
        attr_accessor :lms_group

        def initialize(learning_item:)
          self.lms_group = learning_item.lms_data
          super()
        end

        def call
          {
            yunoo_title: lms_group['name']
          }
        end
      end
    end
  end
end
