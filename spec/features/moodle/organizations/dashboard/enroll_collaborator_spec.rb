require 'rails_helper'

RSpec.describe(
  'Moodle::Collaborator enrollment',
  type: :feature,
  js: true,
  moodle: true,
  signed_in_organization_owner_context: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :published, :with_moodle_course, account:) }

  before do
    CatalogsProduct.create!(catalog: account.default_catalog, product:, account:)
    # adding a collaborator to the organization
    visit organization_path(I18n.locale, organization)
  end
  context 'with a buy mode organization' do
    context 'with enough credit' do
      before do
        create(:organization_credit, organization:, account:, product:)
      end
      it 'enrolls a collaborator' do
        click_on 'Vos collaborateurs (1)'
        click_on 'Inscrire'
        check 'learning_item_global_product_ids[]', match: :first
        click_on 'Valider'

        accept_confirm do
          click_on 'Valider'
        end
        expect(page).to have_content('vos invitations ont été envoyées.')
      end
    end

    context 'without enough credit' do
      it 'does not enrolls a collaborator' do
        # click_on 'Vos collaborateurs (1)'
        # click_on 'Inscrire'
        # find('.cursor-pointer').click
        # check 'learning_item_global_product_ids[]', match: :first
        # expect button valider of not being activated
      end
    end
  end

  context 'with a budget mode organization' do
    context 'with enough budget' do
      it 'enrolls a collaborator' do
        # create shared example ?
        #  expect(page).to have_content('vos invitations ont été envoyées.')
      end
    end

    context 'without enough budget' do
      it 'doesnt enroll the collaborator' do
        # click_on 'Vos collaborateurs (1)'
        # click_on 'Inscrire'
        # find('.cursor-pointer').click
        # check 'learning_item_global_product_ids[]', match: :first
        # expect button valider of not being activated
      end
    end
  end
end
