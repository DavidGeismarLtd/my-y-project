require 'rails_helper'
RSpec.describe(
  'Moodle :: Direct Buy a free product',
  type: :feature,
  js: true,
  moodle: true,
  features_base_context: true,
  signed_in_customer_context: true,
  moodle_direct_buy_context: true
) do
  let(:stripe_checkout_mode) { 'free' }
  context 'when learning item is a moodle course' do
    let(:learning_item) { create(:moodle_course, account:) }
    context 'When a signed in user is subscribing to a free product' do
      it 'ends up on the stripe checkout page for the one time payment product' do
        click_on "S'inscrire"
        expect(page).to have_current_path("/thank-you?free_product_id=#{product.id}")
      end
    end
  end
end
