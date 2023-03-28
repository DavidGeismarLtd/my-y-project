require 'rails_helper'
RSpec.describe(
  'RiseUp::Direct Buy a free product',
  type: :feature,
  js: true,
  rise_up: true,
  features_base_context: true,
  signed_in_customer_context: true,
  rise_up_direct_buy_context: true
) do
  let(:stripe_checkout_mode) { 'free' }
  context 'when learning item is a training' do
    let(:learning_item) { create(:rise_up_training, account:) }
    context 'When a signed in subscribing ot a free product' do
      it 'ends up on the stripe checkout page for the one time payment product' do
        click_on "S'inscrire"
        expect(page).to have_current_path("/thank-you?free_product_id=#{product.id}")
      end
    end
  end
end
