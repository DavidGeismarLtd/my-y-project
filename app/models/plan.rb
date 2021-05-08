class Plan < ApplicationRecord
  ICONS = {
    basic: 'sitting-8',
    essential: 'standing-23',
    premium: 'standing-10'
  }.freeze
  monetize :price_cents
  validates :price_cents, presence: true
  validates :name, presence: true
  has_many :accounts, through: :plan_subscriptions
end
