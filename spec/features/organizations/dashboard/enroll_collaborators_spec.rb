require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_organization_owner_context')

RSpec.describe 'Collaborators enrollment', type: :feature, js: true do
  # first
  include_context 'features_base_context'
  include_context 'account_with_enterprise_feature_context'
  include_context 'signed_in_organization_owner_context'

  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :with_program_with_future_start_date_sessions, account:) }

  context 'organization in credit mode' do
    context 'with enough credit' do
      before do
        create(:organization_credit, organization:, account:, product:)
        visit organization_path(organization)
      end
      it 'enrolls a collaborator' do
        click_on 'Vos formations (1)'
        first(:css, 'table > tbody').click
        find_button('Inscrire', match: :first).click
        check 'collaborator_ids[]', match: :first
        click_on 'Valider'
        accept_confirm do
          click_on 'Valider'
        end
        expect(page).to have_content('vos invitations ont été envoyées.')
      end
    end
  end
end
