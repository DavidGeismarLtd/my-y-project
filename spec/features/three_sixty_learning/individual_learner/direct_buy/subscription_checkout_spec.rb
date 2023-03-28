require 'rails_helper'
RSpec.describe(
  '360Learning::Direct Buy a free product',
  type: :feature,
  js: true,
  three_sixty_learning: true,
  features_base_context: true,
  signed_in_customer_context: true,
  three_sixty_learning_direct_buy_context: true
) do
  context 'subscription product' do
    let(:stripe_price_id) { 'price_1M9Qm0AR2BXLFdw0utlCUVyt' }
    let(:stripe_product_id) { 'prod_MtDCFHQ22jG2mV' }
    let(:stripe_checkout_mode) { 'subscription' }
    context 'when learning item is a program' do
      let(:learning_item) { create(:program, :with_future_start_date_sessions, account:) }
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
      let(:learning_item) { create(:group, account:) }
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
