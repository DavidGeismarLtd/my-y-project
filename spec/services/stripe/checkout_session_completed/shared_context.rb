require 'rails_helper'

RSpec.shared_context 'checkout_session_completed_context', shared_context: :metadata do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
  end

  let(:shop) do
    create(
      :shop,
      account:,
      current_month_revenue: 100,
      total_revenue: 100
    )
  end

  let(:expanded_checkout_session) do
    build(
      :stripe_checkout_session,
      amount_total: 100,
      payment_intent: build(
        :stripe_payment_intent,
        application_fee_amount: 50
      ),
      metadata: build(
        :stripe_metadata,
        user_id: customer.id,
        shop_id: shop.id
      )
    )
  end

  let(:stripe_event) do
    create(:stripe_event, account:)
  end

  let(:customer) do
    create(
      :user,
      account:
    )
  end
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    allow(OrderFulfillmentService).to receive(:call).and_return(nil)
    allow(Stripe::Checkout::Session).to receive(:retrieve).and_return(expanded_checkout_session)
  end

  let(:subject) do
    Stripe::CheckoutSessionCompletedService.call(
      checkout_session: expanded_checkout_session,
      stripe_event:,
      account:
    )
  end
end
