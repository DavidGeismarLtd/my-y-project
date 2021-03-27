class Plan < ApplicationRecord
  ICONS = {
    basic: 'sitting-8',
    essential: 'standing-10',
    premium: 'standing-23'
  }.freeze
  validates :price_in_cents, presence: true
  validates :name, presence: true
  has_many :accounts, through: :plan_subscriptions
end
