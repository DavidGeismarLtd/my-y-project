require 'rails_helper'

RSpec.describe ApplicationFeeRefundService do
  describe '.perform' do
    let(:account) do
      create(
        :account
      )
    end

    let(:shop) do
      create(
        :shop,
        account: account,
        current_month_revenue: current_month_revenue
      )
    end

    subject do
      ApplicationFeeRefundService.call(
        payment_transaction
      )
    end
    it 'should call Stripe::ApplicationFee.create_refund with the right amount and application fee'
  end
end
