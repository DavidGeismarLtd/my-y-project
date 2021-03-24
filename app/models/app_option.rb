class AppOption < ApplicationRecord
  validates :price_in_cents, presence: true
  validates :name, presence: true
  has_many :accounts, through: :options_subscriptions
end
