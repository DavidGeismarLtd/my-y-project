require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')

RSpec.describe(
  '360Learning::Direct Buy a product',
  type: :feature,
  js: true,
  three_sixty_learning: true,
  signed_in_organization_owner_context: true
) do
  # first
  include_context 'direct_buy_context'

  context 'one time payment product' do
    context 'when learning item is a program' do
      let(:learning_item) { create(:program, :with_future_start_date_sessions, account:) }
      context 'When a signed in organization_owner is buying a product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on 'Former vos collaborateurs'
          click_on 'Acheter dès maintenant'
          expect(current_url).to match('checkout')
          expect(page).to have_content('20,00 €')
          expect(page).to have_content('Mon parcours de formation programmation')
        end
      end
    end
    context 'when learning item is a group' do
      let(:learning_item) { create(:group, account:) }
      context 'When a signed in organization_owner is buying a product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on 'Former vos collaborateurs'
          click_on 'Acheter dès maintenant'
          expect(current_url).to match('checkout')
          expect(page).to have_content('20,00 €')
          expect(page).to have_content('Mon parcours de formation programmation')
        end
      end
    end
  end
end
