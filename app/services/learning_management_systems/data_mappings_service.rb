module LearningManagementSystems
  class DataMappingsService < ApplicationService
    attr_accessor :learning_item

    def initialize(learning_item:)
      self.learning_item = learning_item
      super()
    end

    def call
      case learning_item.class.to_s
      when 'ThreeSixtyLearning::Program'
        ::LearningManagementSystems::ThreeSixtyLearning::DataMappings::ProgramService.call(learning_item:)
      when 'ThreeSixtyLearning::Path'
        ::LearningManagementSystems::ThreeSixtyLearning::DataMappings::PathService.call(learning_item:)
      when 'ThreeSixtyLearning::Group'
        ::LearningManagementSystems::ThreeSixtyLearning::DataMappings::GroupService.call(learning_item:)
      when 'Moodle::Course'
        ::LearningManagementSystems::Moodle::DataMappings::CourseService.call(learning_item:)
      when 'RiseUp::Training'
        ::LearningManagementSystems::RiseUp::DataMappings::TrainingService.call(learning_item:)
      when 'RiseUp::TrainingPath'
        ::LearningManagementSystems::RiseUp::DataMappings::TrainingPathService.call(learning_item:)
      when 'RiseUp::Group'
        ::LearningManagementSystems::RiseUp::DataMappings::GroupService.call(learning_item:)
      when 'CanvasInstructure::Group'
        ::LearningManagementSystems::CanvasInstructure::DataMappings::GroupService.call(learning_item:)
      when 'CanvasInstructure::Course'
        ::LearningManagementSystems::CanvasInstructure::DataMappings::CourseService.call(learning_item:)
      when 'Moodle::Group'
        ::LearningManagementSystems::Moodle::DataMappings::GroupService.call(learning_item:)
      when 'CanvasInstructure::Course'
        ::LearningManagementSystems::CanvasInstructure::DataMappings::CourseService.call(learning_item:)

        # INSERT_NEW_LMS_DATA_MAPPING_SERVICE
      end
    end
  end
end
