require 'rails_helper'
RSpec.describe(
  'RiseUp::Cart checkout',
  type: :feature,
  js: true,
  rise_up: true,
  signed_in_customer_context: true,
  features_base_context: true,
  rise_up_direct_buy_context: true
) do
  context 'one time payment product' do
    context 'when learning item is a training' do
      context 'when item is not already in the cart' do
        context 'without session groups' do
          let(:learning_item) { create(:rise_up_training, account:) }
          context 'When a signed in user is buying a product' do
            it 'shows the success message' do
              click_on 'Ajouter au panier'
              expect(page).to have_content('Formation 1 - fr a bien été ajouté au panier')
            end
            it 'shows the product info on the cart recap page' do
              click_on 'Ajouter au panier'
              click_on 'Accéder au panier'
              expect(page).to have_content('€20')
              expect(page).to have_content('Formation 1')
            end

            it 'performs the checkout correctly' do
              click_on 'Ajouter au panier'
              click_on 'Accéder au panier'
              click_on 'Payer'
              expect(page).to have_current_path(/checkout/, url: true, wait: 10)
              expect(page).to have_content('20,00 €')
              expect(page).to have_content('Mon parcours de formation programmation')
            end
          end
        end
        context 'with session groups in in session selectable mode' do
          let(:sessions_selection_mode) { 'display_sessions_with_future_start_date' }
          let(:learning_item) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
          context 'When a signed in user is buying a product' do
            it 'shows the sessions modal' do
              click_on 'CHOISIR UNE SESSION'
              expect(page).to have_content('Veuillez selectionner une session')
            end
            it 'shows the success message' do
              click_on 'CHOISIR UNE SESSION'
              click_on 'Ajouter au panier'
              expect(page).to have_content('Formation 1 - fr a bien été ajouté au panier')
            end
            it 'shows the product info on the cart recap page' do
              click_on 'CHOISIR UNE SESSION'
              click_on 'Ajouter au panier'
              click_on 'Accéder au panier'
              expect(page).to have_content('€20')
              expect(page).to have_content('Formation 1')
            end

            it 'performs the checkout correctly' do
              click_on 'CHOISIR UNE SESSION'
              click_on 'Ajouter au panier'
              click_on 'Accéder au panier'
              click_on 'Payer'
              expect(page).to have_current_path(/checkout/, url: true, wait: 10)
              expect(page).to have_content('20,00 €')
              expect(page).to have_content('Mon parcours de formation programmation')
            end
          end
        end
      end
    end
  end
end
