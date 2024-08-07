module LmsObjectSupport
  extend ActiveSupport::Concern
  included do
    include Tenantable
    extend FriendlyId
    include LifecycleSupport
    include LmsBaseValidations
    friendly_id :lms_name, use: :scoped, scope: :account_id
    validates :slug, uniqueness: { scope: :account_id }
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
