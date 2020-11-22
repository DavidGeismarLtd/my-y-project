class CallbackFormSubmission
  include ActiveModel::Model
  attr_accessor :first_name, :last_name, :email, :message, :phone_number, :program_id, :company_name

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true
  validates :message, presence: true
  validates :phone_number, presence: true
  validates :program_id, presence: true
  validates :company_name, presence: true
end
