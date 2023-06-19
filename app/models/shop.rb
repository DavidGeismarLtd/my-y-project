# == Schema Information
#
# Table name: shops
#
#  id                           :bigint           not null, primary key
#  current_month_revenue        :integer          default(0)
#  payment_config               :jsonb            not null
#  total_application_fee_amount :integer          default(0)
#  total_revenue                :integer          default(0)
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#  account_id                   :bigint           not null
#
# Indexes
#
#  index_shops_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Shop < ApplicationRecord
  include Tenantable
  # associations
  has_many :payment_transactions, dependent: :destroy
  # Check how to do that

  def takes_commission?
    payment_config['fixed_fee'].positive? ||
      payment_config['first_tier_percentage'].positive? ||
      payment_config['second_tier_percentage'].positive? ||
      payment_config['third_tier_percentage'].positive?
  end

  def update_revenue(amount_received, application_fee_amount)
    update(
      total_revenue: total_revenue + amount_received,
      current_month_revenue: current_month_summed_transactions,
      total_application_fee_amount: total_application_fee_amount + application_fee_amount
    )
  end

  def current_month_summed_transactions
    now = Time.now

    payment_transactions.where(
      created_at: now.beginning_of_month..now.end_of_day
    ).sum(:total_with_tax_cents) || 0
  end
end
