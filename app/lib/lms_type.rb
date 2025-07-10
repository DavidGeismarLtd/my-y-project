class LmsType
  def self.namespace_for(lms_type)
    case lms_type
    when 'three_sixty_learning'
      LearningManagementSystems::ThreeSixtyLearning
    when 'rise_up'
      LearningManagementSystems::RiseUp
    when 'moodle'
      LearningManagementSystems::Moodle
    when 'yunoo'
      LearningManagementSystems::Yunoo
    when 'canvas_instructure'
      LearningManagementSystems::CanvasInstructure
      # INSERT_NEW_LMS_TYPE
    end
  end
end
