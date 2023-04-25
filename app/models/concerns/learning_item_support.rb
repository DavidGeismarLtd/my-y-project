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

  LMS.each do |lms|
    define_method("is_#{lms}?") do
      self.class.to_s.underscore.starts_with?(lms)
    end
  end
end
