require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'rise_up_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'with_pages_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_customer_context')
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')
require Rails.root.join('spec', 'contexts', 'features', 'rise_up', 'direct_buy_api_calls_context')
RSpec.describe '360Learning::Direct Buy a free product', type: :feature, js: true do
  include_context 'with_pages_context'
  include_context 'rise_up_account_context'
  include_context 'signed_in_customer_context'
  include_context 'direct_buy_context'
  include_context 'rise_up/direct_buy_api_calls_context'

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
  context 'when learning item is a SessionGroup' do
    let(:training) { create(:rise_up_training, account:) }
    let(:learning_item) { create(:rise_up_session_group, account:, training:) }
    context 'When a signed in user is buying a product' do
      it 'redirect to the thank you page' do
        click_on "S'inscrire"
        expect(page).to have_current_path("/thank-you?free_product_id=#{product.id}")
      end
    end
  end
end
