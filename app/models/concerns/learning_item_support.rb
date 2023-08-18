module LearningItemSupport
  extend ActiveSupport::Concern
  included do
    include Tenantable
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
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

  def has_image_from_lms?
    return true if HAS_IMAGE_FROM_LMS_CLASSES.include?(self.class.to_s)

    false
  end

  def image_from_lms(options = {})
    return nil unless has_image_from_lms?

    case account&.lms_type
    when 'three_sixty_learning'
      return scaled_image_url(options) if default_lms_image_valid?
    when 'rise_up'
      return learning_item.banner if learning_item.banner
      return learning_item.img if learning_item.img
    end
  end

  LMS.each do |lms|
    define_method("is_#{lms}?") do
      self.class.to_s.underscore.starts_with?(lms)
    end
  end
end
