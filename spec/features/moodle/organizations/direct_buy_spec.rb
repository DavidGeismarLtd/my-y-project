require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')

RSpec.describe(
  'Moodle::Direct Buy a product',
  type: :feature,
  js: true,
  moodle: true,
  signed_in_organization_owner_context: true
) do
  # first
  include_context 'direct_buy_context'

  context 'one time payment product' do
    context 'when learning item is a moodle course' do
      let(:learning_item) { create(:moodle_course, account:) }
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

Une erreur est survenue. Merci de contacter l'administrateur du site : Invalid value for `metadata`. Metadata must be a single object containing key-value pairs. See the metadata documentation for more details: https://docs.stripe.com/api/metadata

