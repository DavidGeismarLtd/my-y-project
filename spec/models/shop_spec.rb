# frozen_string_literal: true

# == Schema Information
#
# Table name: shops
#
#  id                           :bigint           not null, primary key
#  currency                     :string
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
require 'rails_helper'

RSpec.describe Shop, type: :model do
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config
    )
  end

  let(:shop) do
    create(
      :shop,
      account:
    )
  end

  let(:stripe_event_1) do
    create(
      :stripe_event,
      account:
    )
  end

  let(:stripe_event_2) do
    create(
      :stripe_event,
      account:
    )
  end
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end

  describe 'current_month_summed_transactions' do
    context 'with no transactions in the current month' do
      it 'sums transactions' do
        expect(shop.current_month_summed_transactions).to eq(0)
      end
    end

    context 'with transactions in the current month' do
      # FIX: Using `create` does not work here. Why?
      let!(:transaction1) do
        build(
          :payment_transaction,
          total_with_tax_cents: 150,
          created_at: Date.today,
          stripe_event: stripe_event_1,
          account:,
          shop:
        ).save!
      end

      let!(:transaction2) do
        build(
          :payment_transaction,
          stripe_event: stripe_event_2,
          total_with_tax_cents: 170,
          created_at: Date.today.beginning_of_month,
          account:,
          shop:
        ).save!
      end

      it 'sums transactions' do
        expect(shop.current_month_summed_transactions).to eq(320)
      end
    end
  end
end
