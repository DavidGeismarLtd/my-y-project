require 'rails_helper'

RSpec.describe(
  '360Learning::Registration Stats',
  type: :feature,
  js: true,
  three_sixty_learning: true,
  signed_in_organization_owner_context: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :with_training_with_future_start_date_session_groups, account:) }

  context 'with registrations' do
    before do
      create(:registration, product:, learning_item: product.learning_item, account:, organization:, user:)
      # allow_any_instance_of(ThreeSixtyLearning::LmsClient).to receive(:retrieve_training_subscription).and_return(
      #   RiseUp::ApiResource::TrainingSubscription.new(
      #     score: 0,
      #     progress: 100,
      #     totaltime: 0,
      #   )
      # )
      visit organization_path(organization)
    end
    # it 'shows the registrations for a user' do
    #   click_on 'Vos collaborateurs (1)'
    #   find('td', text: 'David Geismar', match: :first).click
    #   # find()
    #   # expect(page).to have_content('Détails Apprenant')
    #   # expect(page).to have_selector('#modal-container table', text: product.learning_item.yunoo_title, count: 1)
    # end
  end
end
