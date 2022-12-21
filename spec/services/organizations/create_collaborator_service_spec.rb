require 'rails_helper'

RSpec.describe Organizations::CreateCollaboratorService do
  let(:account) { create(:account, :with_global_config) }
  let(:organization) do
    create(
      :organization,
      create_collaborator_on_lms_from_import:,
      account:
    )
  end
  let(:raw_data) do
    {
      email: 'dageismar@gmail.com',
      first_name: 'David',
      last_name: 'GEISMAR'
    }
  end
  subject do
    Organizations::CreateCollaboratorService.call(
      organization,
      raw_data
    )
  end

  def mock_register_collaborator_service
    allow(IndividualLearners::RegisterCollaboratorToLearningItemService).to receive(:call).with(
      product_learning_items:,
      payment_transaction_id:
    ).and_return(nil)
  end

  context 'when collaborator already in organization' do
    let(:create_collaborator_on_lms_from_import) { false }
    let(:collaborator) do
      create(:collaborator, email: 'dageismar@gmail.com', account:)
    end
    let!(:collaborator_organization) do
      create(
        :organizations_user,
        user: collaborator,
        organization:
      )
    end
    it 'raises an error' do
      expect { subject }.to raise_error(Organizations::ExistingCollabatorError)
    end
  end

  context "when there's a preexisting customer with that email" do
    let(:create_collaborator_on_lms_from_import) { false }
    before do
      customer = build(:user, :customer, account:, email: 'dageismar@gmail.com')
      customer.skip_admin_notification = true
      customer.save!
    end
    it 'doesnt create a new user' do
      expect { subject }.to change { User.count }.by(0)
    end

    it 'adds the customer to the organization' do
      expect { subject }.to change { OrganizationsUser.count }.by(1)
    end
  end

  context 'when collaborator does not exist' do
    context 'when create_collaborator_on_lms_from_import is false' do
      let(:create_collaborator_on_lms_from_import) { false }
      it 'creates the collaborator in the database' do
        expect { subject }.to change { Collaborator.count }.by(1)
      end
    end
    context 'when create_collaborator_on_lms_from_import is true' do
      before do
        allow_any_instance_of(Collaborator).to receive(:find_or_create_on_360).and_return(nil)
        allow_any_instance_of(Learning360::Client).to receive(:add_custom_field_value).and_return(nil)
        allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(nil)
      end
      let(:create_collaborator_on_lms_from_import) { true }
      it 'creates the collaborator on lms' do
        expect_any_instance_of(Collaborator).to receive(:find_or_create_on_360).with(
          raw_data
        )
        subject
      end
    end
  end

  context 'when collaborator exists but not in this organization' do
    before do
      create(
        :collaborator,
        account:,
        email: 'dageismar@gmail.com'
      )
    end
    context 'when create_collaborator_on_lms_from_import is false' do
      let(:create_collaborator_on_lms_from_import) { false }
      it 'adds the collaborator to the organization' do
        expect { subject }.to change { OrganizationsUser.count }.by(1)
      end
    end
  end
end
