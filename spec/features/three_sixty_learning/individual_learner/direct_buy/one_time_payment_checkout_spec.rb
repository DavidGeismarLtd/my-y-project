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
  context 'one time payment product' do
    context 'when learning item is a program' do
      let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
      let(:learning_item) { create(:three_sixty_learning_program, :with_future_start_date_sessions, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on 'Acheter dès maintenant'
          run_one_time_payment_expectations
        end
      end
    end
    context 'when learning item is a group' do
      let(:learning_item) { create(:three_sixty_learning_group, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on 'Acheter dès maintenant'
          run_one_time_payment_expectations
        end
      end
    end
    context 'when learning item is a path' do
      let(:sessions_selection_mode) { 'automatic_earliest_start_date_with_future_end_date' }
      let(:learning_item) { create(:three_sixty_learning_path, :with_future_start_date_sessions, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on 'Acheter dès maintenant'
          run_one_time_payment_expectations
        end
      end
    end
  end
end
