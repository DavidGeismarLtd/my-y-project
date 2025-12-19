require 'rails_helper'

RSpec.shared_context 'stripe_create_checkout_session_service_context', shared_context: :metadata do
  let(:invoicing_service) { 'yunoo' }
  let(:account) do
    create(:account, :with_default_currency_eur, :with_default_language_fr, lms_type: 'three_sixty_learning',
                                                                            invoicing_service:)
  end
  let!(:global_config) { create(:global_config, account:) }
  let!(:shop) { create(:shop, account:) }
  let(:user_type) { :customer }
  let(:user) do
    if user_type == :organization_owner
      create(:user, user_type, lms_id: 'some_random_id', account:, organization:)
    else
      create(:user, user_type, lms_id: 'some_random_id', account:)
    end
  end

  let(:locale) { :en }
  let(:program) { create(:three_sixty_learning_program, account:, author:) }
  let(:checkout_type) { 'direct' }

  let(:acquisition_mode) { 'payment' }
  let(:price_recurring_interval) { nil }
  let(:product) do
    create(
      :product,
      account:,
      stripe_test_price_id: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
      stripe_live_price_id: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
      acquisition_mode:,
      price_recurring_interval:,
      default_price_without_tax_cents: 10_000,
      sessions_selection_mode: 'automatic_next_earliest_future_start_date',
      learning_item: program,
      slug: "my-product-slug"
    )
  end

  let(:quantity) { 1 }

  let(:cart) do
    [{
      learning_item_global_id: program.to_global_id.to_s,
      product_id: product.id,
      quantity:
    }]
  end

  let(:currency) { 'EUR' }

  let(:cart_with_stripe_prices) do
    [{
      learning_item_global_id: program.to_global_id.to_s,
      product_id: product.id,
      quantity: 1,
      stripe_price_id: 'price_1LXyZKKKjaxwtHS65iAm8zHx'
    }]
  end
  let(:author) { create(:author, account:) }

  subject do
    Stripe::CreateCheckoutSessionService.call(
      user:,
      cart:,
      checkout_type:,
      currency:,
      payment_mode: 'test',
      cancel_url: nil,
      success_url: nil
    )
  end

  before do
    I18n.locale = 'fr'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    allow(Stripe::FindOrCreateCustomerService).to receive(:call).and_return('some_customer_id')
    allow(Stripe::Checkout::Session).to receive(:create).and_return(nil)
  end
end
