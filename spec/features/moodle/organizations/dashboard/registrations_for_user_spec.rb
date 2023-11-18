require 'rails_helper'

RSpec.describe(
  'Moodle::Registration for users',
  type: :feature,
  js: true,
  moodle: true,
  signed_in_organization_owner_context: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let(:moodle_course) { create(:moodle_course, account:) }
  let!(:product) { create(:product, learning_item: moodle_course, account:) }

  context 'with registrations' do
    before do
      create(:registration, product:, learning_item: moodle_course, account:, organization:, user:)
      visit organization_path(I18n.locale, organization)
    end
    it 'shows the registrations for a user' do
      click_on 'Vos collaborateurs (1)'
      find('td', text: 'David Geismar', match: :first).click
      expect(page).to have_content('Détails Apprenant')
      expect(page).to have_selector('.modal table', text: moodle_course.yunoo_title.strip, count: 1)
    end
  end
end
