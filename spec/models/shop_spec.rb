# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Shop, type: :model do
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      subdomain: 'test-program'
    )
  end

  let(:shop) do
    create(
      :shop,
      account: account
    )
  end

  describe 'current_month_summed_transactions' do
    context 'with no transactions in the current month' do
      it 'sums transactions' do
        expect(shop.current_month_summed_transactions).to eq(0)
      end
    end
    context 'with transactions in the current month' do
      it 'sums transactions' do
        create(
          :payment_transaction,
          amount: 150,
          created_at: Date.today,
          account: account,
          shop: shop
        )
        create(
          :payment_transaction,
          amount: 170,
          created_at: Date.today.beginning_of_month,
          account: account,
          shop: shop
        )
        expect(shop.current_month_summed_transactions).to eq(320)
      end
    end
  end
end
