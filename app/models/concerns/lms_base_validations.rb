module LmsBaseValidations
  extend ActiveSupport::Concern
  included do
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    # validates :lms_name, presence: true
    validates :lms_data, presence: true
    validates :account, presence: true
  end
end
