require 'rails_helper'

RSpec.describe CustomActions::OnLmsUserCreation::Prestashop do
  describe '.call' do
    let(:subject) do
      CustomActions::OnLmsUserCreation::Prestashop.call(
        payment_transaction:,
        user:
      )
    end
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:user) { create(:user, account:) }
    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      allow(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).to receive(:call).with(anything).and_return(nil)
    end
    context 'when payment_transaction' do
      let(:stripe_address) { build(:stripe_address, country: 'FR').to_h.as_json }
      let(:customer_details) { build(:stripe_customer_details, address: stripe_address).to_h.as_json }
      let(:stripe_checkout_session) { build(:stripe_checkout_session, customer_details:).to_h.as_json }
      let(:payment_transaction) { create(:payment_transaction, account:, user:, stripe_checkout_session:) }
      it 'sends a request to 360Learning to create a new custom field' do
        expect(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).to receive(:call).with(
          user:,
          attributes: {
            values: [
              {
                'customFieldId' => '635fba48d112c8c20bf33165',
                'value' => 'FR'
              }
            ]
          }
        )
        subject
      end
    end
    context 'without payment_transaction and with organization' do
      let(:payment_transaction) { nil }
      let(:organization) { create(:organization, account:, name: 'Agence du test') }
      let!(:organizations_user) { create(:organizations_user, user:, organization:) }
      it 'sends a request to 360Learning to create a new custom fields with the organziation name' do
        expect(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).to receive(:call).with(user:,
                                                                                                            attributes: {
                                                                                                              values: [
                                                                                                                {
                                                                                                                  'customFieldId' => '63ad4383113224a7ae404ddc',
                                                                                                                  'value' => 'Agence du test'
                                                                                                                }
                                                                                                              ]
                                                                                                            })
        subject
      end
    end

    context 'without payment_transaction and without organization' do
      let(:payment_transaction) { nil }
      it 'does not send a request to 360Learning' do
        expect(LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser).not_to receive(:call)
        subject
      end
    end
  end
end
