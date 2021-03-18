class FaqItem < ApplicationRecord
  acts_as_tenant(:account)
  validates :question, :answer, presence: true
  belongs_to :account
  acts_as_list
end
