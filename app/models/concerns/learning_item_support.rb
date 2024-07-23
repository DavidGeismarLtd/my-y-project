module LearningItemSupport
  extend ActiveSupport::Concern
  included do
    include Tenantable
    include LifecycleSupport
    include LmsBaseValidations
  end

  LMS = %w[
    three_sixty_learning
    rise_up
    moodle
  ]
  HAS_IMAGE_FROM_LMS_CLASSES = %w[
    RiseUp::Training
    ThreeSixtyLearning::Program
    ThreeSixtyLearning::Path
  ]

  HAS_COURSE_CONTENT_CLASSES = [
    'RiseUp::Training',
    'ThreeSixtyLearning::Program',
    'ThreeSixtyLearning::Path',
    'Moodle::Course',
    'Moodle::Section'
    # INSERT_NEW_COURSE_CONTENT_CLASS
  ]

  def visible_elements
    case self.class.to_s
    when 'RiseUp::Training'
      modules
    when 'RiseUp::TrainingPath'
      visible_trainings
    when 'ThreeSixtyLearning::Program'
      visible_courses
    when 'ThreeSixtyLearning::Path'
      visible_steps
    when 'Moodle::Course'
      sections
    when 'Moodle::Section'
      modules
    # INSERT_NEW_COURSE_CONTENT_ASSOCIATION
    else
      []
    end
  end

  def has_course_content?
    HAS_COURSE_CONTENT_CLASSES.include?(self.class.to_s) &&
      visible_elements.any?
  end

  def preload_course_content_associations
    case self.class.to_s
    when 'RiseUp::Training'
      { modules: %i[string_translations text_translations] }
    when 'ThreeSixtyLearning::Program'
      { visible_courses_programs: { course: %i[string_translations text_translations] } }
    when 'ThreeSixtyLearning::Path'
      { three_sixty_learning_steps: :string_translations }
    when 'Course::Section'
      { sections: :string_translations }
    when 'Moodle::Section'
      { modules: :string_translations }
    # INSERT_NEW_COURSE_PRELOAD_ASSOCIATION
    else
      {}
    end
  end

  def has_image_from_lms?
    HAS_IMAGE_FROM_LMS_CLASSES.include?(self.class.to_s)
  end

  def image_from_lms(options = {})
    return nil unless has_image_from_lms?

    case account&.lms_type
    when 'three_sixty_learning'
      return scaled_image_url(options) if default_lms_image_valid?
    when 'rise_up'
      return banner if banner
      return img if img
    end
  end

  LMS.each do |lms|
    define_method("is_#{lms}?") do
      self.class.to_s.underscore.starts_with?(lms)
    end
  end
end
