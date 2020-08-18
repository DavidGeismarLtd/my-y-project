class CallbackFormSubmission < ApplicationRecord
  belongs_to :training
  validates :first_name, :last_name, :email, :message, :phone_number, :training, presence: true
end
