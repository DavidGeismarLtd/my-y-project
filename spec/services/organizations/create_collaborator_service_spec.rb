require 'rails_helper'

RSpec.describe Organizations::CreateCollaboratorService do
  let(:lms_type) { 'three_sixty_learning' }
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, lms_type:)
  end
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
      let(:create_collaborator_on_lms_from_import) { true }
      context 'when three_sixty_learning' do
        let(:lms_type) { 'three_sixty_learning' }
        before do
          allow_any_instance_of(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call)
            .with(attributes: raw_data)
        end
        it 'creates the collaborator on three_sixty_learning' do
          expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(
            attributes: raw_data,
            user: anything,
            locale: 'fr',
            groups: anything
          )
          subject
        end

        context 'when organization is linked to a group' do
          let(:group) { create(:three_sixty_learning_group, account:) }
          let!(:organization_group) do
            create(
              :three_sixty_learning_group_item,
              item: organization,
              account:,
              group:
            )
          end
          it 'calls service with group' do
            expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(
              attributes: raw_data,
              user: anything,
              locale: 'fr',
              groups: [group]
            )
            subject
          end
        end

        context 'when authorized params include group_id' do
          let(:group) do
            create(:three_sixty_learning_group, account:, lms_id: 'random-id', lms_data: { _id: 'random_id' })
          end
          let(:raw_data) do
            {
              email: 'dageismar@gmail.com',
              first_name: 'David',
              last_name: 'GEISMAR',
              group_id: group.lms_id
            }
          end
          it 'calls service with group' do
            expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(
              attributes: raw_data,
              user: anything,
              locale: 'fr',
              groups: [group]
            )
            subject
          end
        end

        context 'when authorized params include group_id and organization has group' do
          let(:authorized_param_group) do
            create(:three_sixty_learning_group, account:, lms_id: 'authorize-param-group-id',
                                                lms_data: { _id: 'authorize-param-group-id' })
          end
          let!(:organization_group) do
            create(
              :three_sixty_learning_group,
              account:,
              lms_id: 'organization-group-id',
              lms_data: { _id: 'organization-group-id' }
            )
          end
          let!(:group_item) do
            create(
              :three_sixty_learning_group_item,
              item: organization,
              account:,
              group: organization_group
            )
          end
          let(:raw_data) do
            {
              email: 'dageismar@gmail.com',
              first_name: 'David',
              last_name: 'GEISMAR',
              group_id: authorized_param_group.lms_id
            }
          end
          it 'calls service with group' do
            expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(
              attributes: raw_data,
              user: anything,
              locale: 'fr',
              groups: [organization_group, authorized_param_group]
            )
            subject
          end
        end
      end

      context 'when moodle' do
        let(:lms_type) { 'moodle' }
        before do
          allow(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call)
            .with(
              invoice: nil,
              user: an_instance_of(Collaborator)
            )
        end
        it 'creates the collaborator on moodle' do
          expect(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with(
            invoice: nil,
            user: an_instance_of(Collaborator)
          )
          subject
        end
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
