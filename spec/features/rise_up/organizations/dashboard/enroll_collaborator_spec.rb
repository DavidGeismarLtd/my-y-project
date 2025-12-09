require 'rails_helper'

RSpec.describe(
  'RiseUp::Collaborator enrollment',
  type: :feature,
  js: true,
  rise_up: true,
  signed_in_organization_owner_context: true
) do
  let(:user) { create(:user, :collaborator, first_name: 'David', last_name: 'Geismar', account:) }
  let!(:organization_user) { create(:organizations_user, user:, organization:) }
  before do
    # adding a collaborator to the organization
    visit organization_path(I18n.locale, organization)
  end
  context 'with training with future sessions groups' do
    let!(:product) { create(:product, :published, :with_training_with_future_start_date_session_groups, account:, sessions_selection_mode: 'display_sessions_with_future_start_date' ) }
    context 'with a buy mode organization' do
      context 'with enough credit' do
        before do
          create(:organization_credit, organization:, account:, product:)
        end
        it 'enrolls a collaborator' do
          click_on 'Vos collaborateurs'
          click_on 'Inscrire'
          find('.sessions-caret').click
          find('input[type="radio"][name="learning_item_global_product_ids[]"]', match: :first).click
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

  context 'with training without future sessions groups' do
    let!(:product) { create(:product, :published, :with_training_with_future_start_date_session_groups, account:, sessions_selection_mode: "display_sessions_with_future_end_date" ) }
    context 'with a buy mode organization' do
      context 'with enough credit' do
        before do
          create(:organization_credit, organization:, account:, product:)
        end
        xit 'enrolls a collaborator' do
          # TODO: Fix this test, the class is not always visible.
          click_on 'Vos collaborateurs'
          click_on 'Inscrire'
          find('.sessions-caret').click
          find('input[type="radio"][name="learning_item_global_product_ids[]"]', match: :first).click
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
end
