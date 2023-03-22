module LearningItemSupport
  extend ActiveSupport::Concern
  LMS = %w[
    three_sixty_learning
    rise_up
    moodle
  ]

  LMS.each do |lms|
    define_method("is_#{lms}") do
      self.class.to_s.underscore.starts_with?(lms)
    end
  end
end
