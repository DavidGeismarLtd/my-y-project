class CallbackFormSubmission < ApplicationRecord
  belongs_to :program
  validates :first_name, :last_name, :email, :message, :phone_number, :program, presence: true
end
