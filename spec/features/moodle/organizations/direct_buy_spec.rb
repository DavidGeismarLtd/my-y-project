require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')

RSpec.describe(
  'Moodle::Direct Buy a product',
  type: :feature,
  js: true,
  moodle: true,
  signed_in_organization_owner_context: true
) do
  include_context 'direct_buy_context'

  context 'one time payment product' do
    context 'when learning item is a moodle course' do
      let(:learning_item) { create(:moodle_course, account:) }
      context 'When a signed in organization_owner is buying a product' do
        it 'ends up on the stripe checkout page for the one time payment product' do
          click_on 'Ajouter vos collaborateurs'
          click_on 'Acheter dès maintenant'
          expect(page).to have_current_path(/checkout/, url: true, wait: 10)
          # We intentionally don't assert on content rendered by Stripe's hosted page,
          # as its DOM and visibility rules are outside our control and change over time.
        end
      end
    end
  end
end
