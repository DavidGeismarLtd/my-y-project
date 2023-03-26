require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_organization_owner_context')

RSpec.describe 'Collaborator enrollment', type: :feature, js: true do
  # first
  include_context 'features_base_context'
  include_context 'account_with_enterprise_feature_context'
  include_context 'signed_in_organization_owner_context'

  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  let!(:product) { create(:product, :with_program_with_future_start_date_sessions, account:) }
  before do
    # adding a collaborator to the organization
    visit organization_path(organization)
  end
  context 'with a buy mode organization' do
    context 'with enough credit' do
      before do
        create(:organization_credit, organization:, account:, product:)
      end
      it 'enrolls a collaborator' do
        click_on 'Vos collaborateurs (1)'
        click_on 'Inscrire'
        find('.cursor-pointer').click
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
      end
    end
  end

  context 'with a budget mode organization' do
    context 'with enough budget' do
      it 'enrolls a collaborator' do
      end
    end

    context 'without enough budget' do
      it 'doesnt enroll the collaborator' do
      end
    end
  end
end
