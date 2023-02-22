# == Schema Information
#
# Table name: plans
#
#  id             :bigint           not null, primary key
#  name           :string
#  price_cents    :integer          default(0), not null
#  price_currency :string           default("USD"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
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
