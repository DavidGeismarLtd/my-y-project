require 'rails_helper'

RSpec.describe(
  '360Learning::Registrations for learning item',
  type: :feature,
  js: true,
  signed_in_organization_owner_context: true,
  three_sixty_learning: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) do
    create(:product, :published, :with_program_with_future_start_date_sessions,
           sessions_selection_mode: 'automatic_next_earliest_future_start_date', account:)
  end

  context 'with registrations' do
    before do
      CatalogsProduct.create!(catalog: account.default_catalog, product:, account:)
      create(:registration, product:, learning_item: product.three_sixty_learning_program.sessions.first, account:, organization:,
                            user:)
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
