module Lms
  module BaseValidations
    extend ActiveSupport::Concern
    included do |base|
      # think wether or not that should change for three_sixty_learning_steps
      base.class_attribute :skip_uniqueness_validation
      self.skip_uniqueness_validation = false
      validates :lms_id, presence: true, uniqueness: { scope: :account_id }, unless: :skip_uniqueness_validation?
      # TODO: check where this was orginally used
      # validates :lms_name, uniqueness: { scope: :account_id }, unless: :skip_uniqueness_validation?
      # validates :lms_name, presence: true
      validates :lms_data, presence: true
      validates :account, presence: true
    end

    def skip_uniqueness_validation?
      self.class.skip_uniqueness_validation
    end
  end
end
