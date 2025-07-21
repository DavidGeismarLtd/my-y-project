# == Schema Information
#
# Table name: app_options
#
#  id             :bigint           not null, primary key
#  name           :string           not null
#  price_cents    :integer          default(0), not null
#  price_currency :string           default("EUR"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
class AppOption < ApplicationRecord
  # monetize :price_cents
  # validates :price_cents, presence: true
  validates :name, presence: true
  has_many :accounts, through: :options_subscriptions
end
