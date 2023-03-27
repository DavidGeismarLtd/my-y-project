require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'moodle_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'with_pages_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_customer_context')
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')
require Rails.root.join('spec', 'contexts', 'features', 'moodle', 'direct_buy_api_calls_context')

RSpec.describe 'Moodle :: Direct Buy a free product', type: :feature, js: true do
  include_context 'moodle_account_context'
  include_context 'with_pages_context'
  include_context 'signed_in_customer_context'
  include_context 'direct_buy_context'
  include_context 'moodle/direct_buy_api_calls_context'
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
