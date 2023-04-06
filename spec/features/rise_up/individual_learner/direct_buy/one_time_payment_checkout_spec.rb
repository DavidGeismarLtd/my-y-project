require 'rails_helper'
RSpec.describe(
  'RiseUp::Direct Buy a product',
  type: :feature,
  js: true,
  rise_up: true,
  signed_in_customer_context: true,
  features_base_context: true,
  rise_up_direct_buy_context: true
) do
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
      context 'with product in session selectable mode' do
        let(:sessions_selection_mode) { 'display_sessions_with_future_start_date' }
        let(:learning_item) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
        context 'When a signed in user is buying a product' do
          it 'ends up on the stripe checkout page for the one time payment product' do
            click_on 'CHOISIR UNE SESSION'
            expect(page).to have_content('Veuillez selectionner une session')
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
