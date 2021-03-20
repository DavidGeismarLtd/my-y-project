class Plan < ApplicationRecord
  validates :price_in_cents, presence: true
  validates :name, presence: true
  has_many :accounts, through: :plan_subscriptions
end
