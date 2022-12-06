require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_organization_owner_context')
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')

RSpec.describe 'Direct Buy a product', type: :feature, js: true do
  # first
  include_context 'features_base_context'
  include_context 'account_with_enterprise_feature_context'
  include_context 'signed_in_organization_owner_context'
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
