require 'rails_helper'

RSpec.describe(
  '360Learning::Registration for users',
  type: :feature,
  js: true,
  three_sixty_learning: true,
  signed_in_organization_owner_context: true
) do
  let(:lms_type) { 'three_sixty_learning' }
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) do
    create(:product, :with_program_with_future_start_date_sessions,
           sessions_selection_mode: 'automatic_next_earliest_future_start_date', account:)
  end
  let(:session) { product.three_sixty_learning_program.sessions.first }

  context 'with registrations' do
    before do
      create(:registration, product:, learning_item: session, account:, organization:, user:)
      visit organization_path(I18n.locale, organization)
    end
    it 'shows the registrations for a user' do
      click_on 'Vos collaborateurs (1)'
      find('td', text: 'David Geismar', match: :first).click
      expect(page).to have_content('Détails Apprenant')
      expect(page).to have_selector('.modal table', text: session.short_yunoo_title.strip, count: 1)
    end
  end
end
