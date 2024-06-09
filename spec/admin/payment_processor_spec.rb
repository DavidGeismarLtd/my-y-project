require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.feature 'admin functionality' do
  include_context 'basic_account_context'
  include_context 'features_base_context'
  let!(:admin) do
    create(:manager, email: "admin@#{account.subdomain}.com", account:)
  end
  context 'with stripe active false and stripe as payment processor' do
    before do
      account.update(stripe_active: false, payment_processor: 'stripe')
      sign_in admin
      visit admin_root_path
    end

    it 'should display the activate stripe buttton' do
      # expect to find button with id: 'activate-stripe-account',
      # check for id
      expect(page).to have_selector('#activate-stripe-account')
    end
  end

  context 'with stripe active false and nil as payment processor' do
    before do
      account.update(stripe_active: false, payment_processor: nil)
      sign_in admin
      visit admin_root_path
    end

    it 'should not display the activate stripe buttton' do
      # expect not to find button with id: 'activate-stripe-account',
      # check for id
      expect(page).not_to have_selector('#activate-stripe-account')
    end
  end
end
