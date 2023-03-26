require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'rise_up_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'with_pages_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_customer_context')
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')
require Rails.root.join('spec', 'contexts', 'features', 'rise_up', 'direct_buy_api_calls_context')

RSpec.describe 'RiseUp::Direct Buy a product', type: :feature, js: true do
  include_context 'rise_up_account_context'
  include_context 'with_pages_context'
  include_context 'signed_in_customer_context'
  include_context 'direct_buy_context'
  include_context 'rise_up/direct_buy_api_calls_context'
  context 'one time payment product' do
    context 'when learning item is a training' do
      context 'without session groups' do
        let(:learning_item) { create(:rise_up_training, account:) }
        context 'When a signed in user is buying a product' do
          it 'ends up on the stripe checkout page for the one time payment product' do
            click_on 'Acheter dès maintenant'
            expect(current_url).to match('checkout')
            expect(page).to have_content('20,00 €')
            expect(page).to have_content('Mon parcours de formation programmation')
          end
        end
      end
      context 'with session groups' do
        let(:learning_item) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
        context 'When a signed in user is buying a product' do
          it 'ends up on the stripe checkout page for the one time payment product' do
            click_on 'Acheter dès maintenant'
            expect(current_url).to match('checkout')
            expect(page).to have_content('20,00 €')
            expect(page).to have_content('Mon parcours de formation programmation')
          end
        end
      end
    end
  end
end
