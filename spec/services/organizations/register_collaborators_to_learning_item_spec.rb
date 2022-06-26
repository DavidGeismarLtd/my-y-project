require 'rails_helper'

RSpec.describe Organizations::RegisterCollaboratorsToLearningItemService do
  let(:account) { create(:account, :with_global_config) }
  let(:organization) { create(:organization, account: account) }
  let(:organization_id) { organization.id }
  let(:organization_owner) { create(:organization_owner, account: account) }
  let(:organization_owner_id) { organization_owner.id }
  let(:collaborator1) { create(:collaborator, email: 'collab1@gmail.com', account: account) }
  let(:collaborator2) { create(:collaborator, email: 'collab2@gmail.com', account: account) }
  let(:collaborator_ids) { [collaborator1.id] }
  let(:product) { create(:product, account: account) }
  let(:program) { create(:program, account: account) }
  let(:product_id) { product.id }
  let(:organization_id) { organization.id }
  let(:learning_item_global_id) { program.to_global_id.to_s }
  subject do
    Organizations::RegisterCollaboratorsToLearningItemService.call(
      organization_owner_id: organization_owner_id,
      organization_id: organization_id,
      collaborator_ids: collaborator_ids,
      product_id: product_id,
      learning_item_global_id: learning_item_global_id
    )
  end

  context 'when success' do
    context 'with one collaborator' do
      it 'calls CreateAndRegisterCollaboratorToLearningItemService with correct arg once' do
        expect(
          Organizations::CreateAndRegisterCollaboratorToLearningItemService
        ).to receive(:call).with({
                                   organization_id: organization_id,
                                   collaborator_id: collaborator1.id,
                                   product_id: product.id,
                                   learning_item_global_id: learning_item_global_id
                                 }).once
        subject
      end
    end
    context 'with two collaborators' do
      let(:collaborator_ids) { [collaborator1.id, collaborator2.id] }

      it 'calls CreateAndRegisterCollaboratorToLearningItemService with correct arg twice' do
        expect(
          Organizations::CreateAndRegisterCollaboratorToLearningItemService
        ).to receive(:call).twice
        subject
      end
    end

    context 'with errors' do
      # still needs to fix this
      it 'rescues RegisterCollaboratorToLearningItemError and sends a recap email' do
        error = Organizations::RegisterCollaboratorToLearningItemError.new(
          'boom',
          collaborator1,
          program,
          product
        )
        allow(
          Organizations::CreateAndRegisterCollaboratorToLearningItemService
        ).to receive(:call)
          .and_raise(error)

        expect(Organizations::RegisterCollaboratorsMailer).to receive(:with).with(
          organization_owner: organization_owner,
          errors: [error]
        )
        subject
      end
    end
  end
end
