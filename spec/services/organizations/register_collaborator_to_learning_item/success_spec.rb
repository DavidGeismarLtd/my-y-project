require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::RegisterCollaboratorToLearningItemService do
  include_context 'register_collaborator_to_learning_item_context'
  context 'when success' do
    before do
      mock_add_user_to_learning_item_on_lms
    end

    context 'with a training_budget_transaction' do
      let(:training_budget_transaction) do
        create(:training_budget_transaction, organization: organization, account: account)
      end
      it 'creates a new registration with correct data' do
        mock_consideration_for_operation_service({ training_budget_transaction: training_budget_transaction })
        expect { subject }.to change { Registration.count }.by(1)
        registration = Registration.last
        expect(registration.access_status).to eq('granted')
        expect(registration.user).to eq(collaborator)
        expect(registration.program).to eq(program)
        expect(registration.training_budget_transaction).to eq(training_budget_transaction)
      end
    end
    context 'with an organization credit' do
      let(:shop) { create(:shop, account: account) }
      let(:stripe_event) { create(:stripe_event, account: account) }
      let(:payment_transaction) do
        create(
          :payment_transaction,
          account: account,
          user: collaborator,
          shop: shop,
          stripe_event: stripe_event
        )
      end
      let(:organization_credit) do
        create(
          :organization_credit,
          organization: organization,
          account: account,
          product: product,
          payment_transaction: payment_transaction
        )
      end
      it 'creates a new registration with correct data' do
        mock_consideration_for_operation_service({ organization_credit: organization_credit })
        expect { subject }.to change { Registration.count }.by(1)
        registration = Registration.last
        expect(registration.access_status).to eq('granted')
        expect(registration.user).to eq(collaborator)
        expect(registration.program).to eq(program)
        expect(registration.organization_credit).to eq(organization_credit)
      end
    end

    context 'with a free product' do
      it 'creates a new registration with correct data' do
        mock_consideration_for_operation_service({})
        expect { subject }.to change { Registration.count }.by(1)
        registration = Registration.last
        expect(registration.access_status).to eq('granted')
        expect(registration.user).to eq(collaborator)
        expect(registration.program).to eq(program)
        expect(registration.training_budget_transaction).to eq(nil)
        expect(registration.organization_credit).to eq(nil)
      end
    end
  end
end
