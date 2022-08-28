require 'rails_helper'

RSpec.shared_context 'stripe_create_checkout_session_service_context', shared_context: :metadata do
  let(:account) { create(:account, :with_global_config) }
  let!(:shop) { create(:shop, account: account) }
  let(:customer) { create(:user, :customer, learning_360_id: "some_random_id", account: account) }
  let(:locale) { :en }
  let(:cart) do
    [{
      learning_item_global_id: "some_global_id",
      product_id: 'some_product_id'
    }]
  end
  let(:author) { create(:author, account: account) }
  let(:program) { create(:program, account: account, author: author) }

  subject do
    Stripe::CreateCheckoutSessionService.call(
      user: customer,
      cart: cart,
      checkout_type: checkout_type,
      stripe_payment_mode: nil,
      cancel_url: nil,
      success_url: nil
    )
  end

  before do
    allow(Stripe::FindOrCreateCustomerService).to receive(:call).and_return("some_customer_id")
    allow(Stripe::Checkout::Session).to receive(:create).and_return(nil)
  end
end
