require 'rails_helper'

RSpec.describe(
  'Add budget to organization',
  type: :feature,
  js: true,
  three_sixty_learning: true,
  signed_in_organization_owner_context: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let(:organization) { create(:organization, account:, management_mode: 'budget', allow_buy_budget: true) }
  before do
    # adding a collaborator to the organization
    visit organization_path(organization)
  end

  context 'with a budget mode organization, allow_buy_budget' do
    it 'allow adding budget' do
      # click on first match
      click_on 'Racheter du budget de formation', match: :first
      fill_in 'requested_budget', with: 1000
      click_on 'Valider'
      expect(page).to have_content('Achat budget de formation pour une valeur de')
      expect(page).to have_content('1 000,00 €')
    end
  end
end
