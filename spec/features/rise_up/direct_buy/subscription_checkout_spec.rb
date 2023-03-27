require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'rise_up_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'with_pages_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_customer_context')
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')
require Rails.root.join('spec', 'contexts', 'features', 'rise_up', 'direct_buy_api_calls_context')

RSpec.describe '360Learning::Direct Buy a product', type: :feature, js: true do
  include_context 'rise_up_account_context'
  include_context 'with_pages_context'
  include_context 'signed_in_customer_context'
  include_context 'direct_buy_context'
  include_context 'rise_up/direct_buy_api_calls_context'

  context 'subscription product' do
    let(:stripe_price_id) { 'price_1M9Qm0AR2BXLFdw0utlCUVyt' }
    let(:stripe_product_id) { 'prod_MtDCFHQ22jG2mV' }
    let(:stripe_checkout_mode) { 'subscription' }
    context 'when learning item is a training' do
      let(:learning_item) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the subscription product' do
          click_on "S'abonner"
          expect(current_url).to match('checkout')
          expect(page).to have_content('0,99 €')
          expect(page).to have_content('Facturé tous les mois')
          expect(page).to have_content('Abonnement Formations Gold')
        end
      end
    end
    context 'when learning item is a group' do
      let(:learning_item) { create(:rise_up_group, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the subscription product' do
          click_on "S'abonner"
          expect(current_url).to match('checkout')
          expect(page).to have_content('0,99 €')
          expect(page).to have_content('Facturé tous les mois')
          expect(page).to have_content('Abonnement Formations Gold')
        end
      end
    end
  end
end
