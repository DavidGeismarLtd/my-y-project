module LearningManagementSystems
  module CanvasInstructure
    module DataMappings
      class CourseService < ApplicationService
        attr_accessor :lms_course

        def initialize(learning_item:)
          self.lms_course = learning_item.lms_data
          super()
        end

        def call
          {
            yunoo_title: lms_course['name']
          }
        end
      end
    end
  end
end
