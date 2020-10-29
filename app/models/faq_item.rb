class FaqItem < ApplicationRecord
  validates :question, :answer, presence: true

  acts_as_list
end
