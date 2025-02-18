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
  let(:acquisition_mode) { 'free' }
  context '- when learning item is a program' do
    let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
    let(:learning_item) { create(:three_sixty_learning_program, :with_future_start_date_sessions, account:) }
    context 'when session has available seats' do
      context 'When a signed in subscribing ot a free product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on "S'inscrire"
          expect(page).to have_current_path("/fr/thank-you?free_product_id=#{product.id}")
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

      # it 'shows an error message' do
      #   click_on "S'inscrire"
      #   expect(page).to have_content('ne peut plus acceuillir de nouveaux participants. Veuillez choisir une autre session')
      # end
    end
  end
  context '- when learning item is a group' do
    let(:learning_item) { create(:three_sixty_learning_group, lms_name: 'random_name', account:) }
    context '- When a signed in user is buying a product' do
      it 'redirect to the thank you page' do
        click_on "S'inscrire"
        expect(page).to have_current_path("/fr/thank-you?free_product_id=#{product.id}")
      end
    end
  end
  context '- when learning item is a path' do
    let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
    let(:learning_item) { create(:three_sixty_learning_path, :with_future_start_date_sessions, account:) }
    context 'when session has available seats' do
      context 'When a signed in user subscribes to a free product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on "S'inscrire"
          expect(page).to have_current_path("/fr/thank-you?free_product_id=#{product.id}")
        end
      end
    end
    context 'when session is fully booked' do
      pending('not yet implemented on 360Learning side')
    end
  end
end
