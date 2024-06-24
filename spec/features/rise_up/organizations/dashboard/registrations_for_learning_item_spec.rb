require 'rails_helper'

RSpec.describe(
  'RiseUp::Registrations for learning item',
  type: :feature,
  js: true,
  rise_up: true,
  signed_in_organization_owner_context: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :published, :with_training_with_future_start_date_session_groups, account:) }

  context 'with registrations' do
    before do
      CatalogsProduct.create!(catalog: account.default_catalog, product:, account:)
      create(
        :registration,
        product:,
        learning_item: product.available_sessions.first,
        account:,
        organization:,
        user:
      )
      visit organization_path(I18n.locale, organization)
    end
    it 'shows the registrations for a learning_item' do
      click_on 'Vos formations (1)'
      first(:css, 'table > tbody').click
      find('span', text: '1 Collaborateurs inscrits', match: :first).click
      expect(page).to have_content('Inscriptions liées à')
      expect(page).to have_selector('.modal table tr td', text: 'David Geismar', count: 1)
    end
  end
end
