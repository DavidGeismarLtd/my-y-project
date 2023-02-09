require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_organization_owner_context')

RSpec.describe 'Registration for users', type: :feature, js: true do
  # first
  include_context 'features_base_context'
  include_context 'account_with_enterprise_feature_context'
  include_context 'signed_in_organization_owner_context'

  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :with_program_with_future_start_date_sessions, account:) }
  let(:session) { product.program.sessions.first }

  context 'with registrations' do
    before do
      create(:registration, product:, learning_item: session, account:, organization:, user:)
      visit organization_path(organization)
    end
    it 'shows the registrations for a user' do
      click_on 'Vos collaborateurs (1)'
      find('td', text: 'David Geismar', match: :first).click
      expect(page).to have_content('Détails Apprenant')
      expect(page).to have_selector('#modal-container table', text: session.yunoo_title, count: 1)
    end
  end
end
