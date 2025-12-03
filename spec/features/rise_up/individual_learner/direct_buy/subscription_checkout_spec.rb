require 'rails_helper'

RSpec.describe(
  'RiseUp::Direct Buy a product',
  type: :feature,
  js: true,
  rise_up: true,
  signed_in_customer_context: true,
  features_base_context: true,
  rise_up_direct_buy_context: true
) do
  context 'subscription product' do
    # On Stripe test environment, create a product with subscription and a 0.99€ price without taxes.
    # Product should have "Abonnement Formations Gold" as description.
    let(:stripe_price_id) { ENV['STRIPE_TEST_SUBSCRIPTION_PRICE_ID'] }
    let(:stripe_product_id) { ENV['STRIPE_TEST_SUBSCRIPTION_PRODUCT_ID'] }
    let(:acquisition_mode) { 'subscription' }
    context 'when learning item is a training' do
      let(:learning_item) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the subscription product' do
          click_on "S'abonner"
          run_subscription_expectation
        end
      end
    end
    context 'when learning item is a group' do
      let(:learning_item) { create(:rise_up_group, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the subscription product' do
          click_on "S'abonner"
          run_subscription_expectation
        end
      end
    end
  end
end
