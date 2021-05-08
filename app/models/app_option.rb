class AppOption < ApplicationRecord
  monetize :price_cents
  validates :price_cents, presence: true
  validates :name, presence: true
  has_many :accounts, through: :options_subscriptions
end
