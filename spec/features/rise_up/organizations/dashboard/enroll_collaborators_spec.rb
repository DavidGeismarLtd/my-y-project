require 'rails_helper'

RSpec.describe(
  'RiseUp::Collaborators enrollment',
  type: :feature,
  js: true,
  rise_up: true,
  signed_in_organization_owner_context: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :published, :with_training_with_future_start_date_session_groups, account:) }

  context 'organization in credit mode' do
    context 'with enough credit' do
      before do
        CatalogsProduct.create!(catalog: account.default_catalog, product:, account:)
        create(:organization_credit, organization:, account:, product:)
        visit organization_path(I18n.locale, organization)
      end
      it 'enrolls a collaborator' do
        click_on 'Vos formations (1)'
        first(:css, 'table > tbody').click
        find_link('Inscrire', match: :first).click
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
