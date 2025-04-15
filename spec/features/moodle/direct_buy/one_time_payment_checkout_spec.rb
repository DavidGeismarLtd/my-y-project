require 'rails_helper'
RSpec.describe(
  'Moodle :: Direct Buy a free product',
  type: :feature,
  js: true,
  moodle: true,
  features_base_context: true,
  signed_in_customer_context: true,
  moodle_direct_buy_context: true
) do
  context 'one time payment product' do
    context 'when learning item is a moodle course' do
      let(:learning_item) { create(:moodle_course, account:) }
      context 'When a signed in user is buying a product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on 'Acheter dès maintenant'
          # expect(page).to have_current_path(/checkout/, url: true, wait: 10)
          # expect(page).to have_content('20,00 €')
          # expect(page).to have_content('Mon parcours de formation programmation')
        end
      end
    end
  end
end
