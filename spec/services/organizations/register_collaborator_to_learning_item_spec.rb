require 'rails_helper'

RSpec.describe Organizations::RegisterCollaboratorToLearningItemService do
  let(:account) { create(:account, :with_global_config) }
  let(:organization) { create(:organization, account: account) }
  let(:organization_id) { organization.id }
  let(:collaborator) { create(:collaborator, account: account) }
  let(:collaborator_id) { collaborator.id }
  let(:product) { create(:product, account: account) }
  let(:program) { create(:program, account: account) }
  let(:product_id) { product.id }
  let(:learning_item_global_id) { program.to_global_id.to_s }
  let(:organization_id) { organization.id }

  subject do
    Organizations::RegisterCollaboratorToLearningItemService.call(
      organization_id: organization_id,
      collaborator_id: collaborator_id,
      product_id: product_id,
      learning_item_global_id: learning_item_global_id
    )
  end

  def mock_add_user_to_learning_item_on_lms
    allow_any_instance_of(Registration).to receive(:add_user_to_learning_item_on_lms).and_return(nil)
  end

  def mock_consideration_for_operation_service(return_value)
    allow(Organizations::FetchConsiderationForOperationService).to receive(:call).with(
      product_id: product_id,
      organization_id: organization_id,
      learning_item_global_id: learning_item_global_id,
      collaborator_id: collaborator_id
    ).and_return(
      return_value
    )
  end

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

  context 'when errors' do
    context 'ActiveRecord::RecordInvalid' do
      expect { subject }.to raise_error(
        RegisterCollaboratorToLearningItemError,
        I18n.t('errors.unsufficient_credit_or_budget')
      )
    end

    context 'Exceptions::FindOrCreateCollaboratorOn360ServiceError' do
      expect { subject }.to raise_error(
        RegisterCollaboratorToLearningItemError,
        I18n.t('errors.unsufficient_credit_or_budget')
      )
    end

    context 'Exceptions::InsufficientCreditOrBudgetErrorForOperation' do
      expect { subject }.to raise_error(
        RegisterCollaboratorToLearningItemError,
        I18n.t('errors.unsufficient_credit_or_budget')
      )
    end

    context 'Exceptions::RegisterLearnerToLearningItemError' do
      expect { subject }.to raise_error(
        RegisterCollaboratorToLearningItemError,
        I18n.t('errors.unsufficient_credit_or_budget')
      )
    end
  end
end
