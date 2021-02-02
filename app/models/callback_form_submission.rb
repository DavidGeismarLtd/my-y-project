class CallbackFormSubmission
  include ActiveModel::Model
  attr_accessor :first_name, :last_name, :email, :message, :phone_number, :program_id, :company_name,
                :required_expertise

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true
  validates :message, presence: true
  validates :phone_number, presence: true
  validates :program_id, presence: true
  validates :company_name, presence: true
  validates :required_expertise, presence: true
  validates :required_expertise, inclusion: { in: %w[teaching administrative] }
end
