# spec/services/deliver_consideration_for_payment_service_spec.rb
require 'rails_helper'

RSpec.describe DeliverConsiderationForPaymentService do
  let(:user) { instance_double('User', organization_owner?: organization_owner) }
  let(:account) { instance_double('Account', has_lms?: account_has_lms) }
  let(:products_learning_items) { { course_id: 1, module_ids: [2, 3] } }
  let(:locale) { 'fr' }
  let(:payment_transaction) { instance_double('PaymentTransaction') }
  let(:subscription) { instance_double('Subscription') }

  subject(:service_call) do
    described_class.call(
      user:,
      account:,
      products_learning_items:,
      locale:,
      payment_transaction:,
      subscription:
    )
  end

  before do
    allow(Organizations::CreditsCreationService).to receive(:call)
    allow(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to receive(:call)
  end

  context 'when the user is an organization owner' do
    let(:organization_owner) { true }
    let(:account_has_lms) { false }

    it 'calls Organizations::CreditsCreationService' do
      service_call
      expect(Organizations::CreditsCreationService).to have_received(:call).with(
        organization_owner: user,
        products_learning_items:,
        locale:,
        payment_transaction:,
        subscription:
      )
    end

    it 'does not call IndividualLearners::CreateAndRegisterLearnerToLearningItemsService' do
      service_call
      expect(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).not_to have_received(:call)
    end
  end

  context 'when the account has LMS but the user is not an organization owner' do
    let(:organization_owner) { false }
    let(:account_has_lms) { true }

    it 'calls IndividualLearners::CreateAndRegisterLearnerToLearningItemsService' do
      service_call
      expect(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).to have_received(:call).with(
        learner: user,
        products_learning_items:,
        locale:,
        payment_transaction:,
        subscription:
      )
    end

    it 'does not call Organizations::CreditsCreationService' do
      service_call
      expect(Organizations::CreditsCreationService).not_to have_received(:call)
    end
  end

  context 'when neither organization owner nor LMS account' do
    let(:organization_owner) { false }
    let(:account_has_lms) { false }

    it 'does not call any external services' do
      service_call
      expect(Organizations::CreditsCreationService).not_to have_received(:call)
      expect(IndividualLearners::CreateAndRegisterLearnerToLearningItemsService).not_to have_received(:call)
    end
  end
end
