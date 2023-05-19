module LearningManagementSystems
  module Moodle
    module DataMappings
      class CourseService < ApplicationService
        attr_accessor :lms_course

        def initialize(learning_item:)
          self.lms_course = learning_item.lms_data
          super()
        end

        # todo
        def call
          {}
        end
      end
    end
  end
end
