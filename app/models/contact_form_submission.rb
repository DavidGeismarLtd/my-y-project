class ContactFormSubmission
  include ActiveModel::Model
  attr_accessor :first_name, :last_name, :email, :message, :company_name

  validates :first_name, :last_name, :email, :message, presence: true
end
