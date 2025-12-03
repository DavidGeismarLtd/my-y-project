require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')

RSpec.describe(
  'RiseUp::Direct Buy a product',
  type: :feature,
  js: true,
  rise_up: true,
  signed_in_organization_owner_context: true
) do
  # first
  include_context 'direct_buy_context'
  context 'one time payment product' do
    context 'when learning item is a training' do
      let(:learning_item) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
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
    context 'when learning item is a group' do
      let(:learning_item) { create(:rise_up_group, account:) }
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
