class LmsType
  def self.namespace_for(lms_type)
    case lms_type
    when 'three_sixty_learning'
      LearningManagementSystems::ThreeSixtyLearning
    when 'rise_up'
      LearningManagementSystems::RiseUp
    when 'moodle'
      LearningManagementSystems::Moodle
    end
  end
end
