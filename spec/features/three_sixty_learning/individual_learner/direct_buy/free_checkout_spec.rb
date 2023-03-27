require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'three_sixty_learning_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'with_pages_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_customer_context')
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')
require Rails.root.join('spec', 'contexts', 'features', 'three_sixty_learning', 'direct_buy_api_calls_context')
RSpec.describe '360Learning::Direct Buy a free product', type: :feature, js: true do
  include_context 'with_pages_context'
  include_context 'three_sixty_learning_account_context'
  include_context 'signed_in_customer_context'
  include_context 'direct_buy_context'
  include_context 'three_sixty_learning/direct_buy_api_calls_context'

  let(:lms_type) { 'three_sixty_learning' }
  let(:stripe_checkout_mode) { 'free' }
  context 'when learning item is a program' do
    let(:learning_item) { create(:program, :with_future_start_date_sessions, account:) }
    context 'when session has available seats' do
      context 'When a signed in subscribing ot a free product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on "S'inscrire"
          expect(page).to have_current_path("/thank-you?free_product_id=#{product.id}")
        end
      end
    end
    context 'when session is fully booked' do
      before do
        allow_any_instance_of(DirectCheckoutsController).to receive(:session_checkout_has_available_seats).and_return(false)
      end
      it 'redirects to the product page' do
        click_on "S'inscrire"
        expect(page).to have_current_path(product_path(product, locale: 'fr'))
      end

      it 'shows an error message' do
        click_on "S'inscrire"
        expect(page).to have_content('ne peut plus acceuillir de nouveaux participants. Veuillez choisir une autre session')
      end
    end
  end
  context 'when learning item is a group' do
    let(:learning_item) { create(:group, account:) }
    context 'When a signed in user is buying a product' do
      it 'redirect to the thank you page' do
        click_on "S'inscrire"
        expect(page).to have_current_path("/thank-you?free_product_id=#{product.id}")
      end
    end
  end
  context 'when learning item is a path' do
  end
end
