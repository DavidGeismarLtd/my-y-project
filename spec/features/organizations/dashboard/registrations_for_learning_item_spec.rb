require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_organization_owner_context')

RSpec.describe 'Registrations for learning item', type: :feature, js: true do
  # first
  include_context 'features_base_context'
  include_context 'account_with_enterprise_feature_context'
  include_context 'signed_in_organization_owner_context'

  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :with_program_with_future_start_date_sessions, account:) }

  context 'with registrations' do
    before do
      create(:registration, product:, learning_item: product.program.sessions.first, account:, organization:,
                            user:)
      visit organization_path(organization)
    end
    it 'shows the registrations for a learning_item' do
      click_on 'Vos formations (1)'
      first(:css, 'table > tbody').click
      find('span', text: '1 Collaborateurs inscrits', match: :first).click
      expect(page).to have_content('Inscriptions liées à')
      expect(page).to have_selector('#modal-container table tr td', text: 'David Geismar', count: 1)
    end
  end
end
