require 'rails_helper'

RSpec.describe Organizations::RegisterCollaboratorToLearningItemsService do
  let(:account) { create(:account, :with_global_config) }
  let(:organization) { create(:organization, account: account) }
  let(:organization_id) { organization.id }
  let(:organization_owner) { create(:organization_owner, account: account) }
  let(:organization_owner_id) { organization_owner.id }
  let(:collaborator) { create(:collaborator, account: account) }
  let(:collaborator_id) { collaborator.id }
  let(:product1) { create(:product, account: account) }
  let(:product2) { create(:product, account: account) }
  let(:program1) { create(:program, account: account) }
  let(:program2) { create(:program, account: account) }
  let(:product_id) { product.id }
  let(:organization_id) { organization.id }
  let(:learning_item_global_product_ids) do
    [
      "#{program1.to_global_id}-#{product1.id}"
    ]
  end
  subject do
    Organizations::RegisterCollaboratorToLearningItemsService.call(
      organization_id: organization_id,
      collaborator_id: collaborator_id,
      organization_owner_id: organization_owner_id,
      learning_item_global_product_ids: learning_item_global_product_ids
    )
  end

  context 'when success' do
    context 'with one learning_item_product' do
      it 'calls CreateAndRegisterCollaboratorToLearningItemService with correct arg once' do
        expect(
          Organizations::CreateAndRegisterCollaboratorToLearningItemService
        ).to receive(:call).with({
                                   organization_id: organization_id,
                                   collaborator_id: collaborator_id,
                                   product_id: product1.id.to_s,
                                   learning_item_global_id: program1.to_global_id.to_s
                                 }).once
        subject
      end
    end
    context 'with two learning_item_products' do
      let(:learning_item_global_product_ids) do
        [
          "#{program1.to_global_id}-#{product1.id}",
          "#{program2.to_global_id}-#{product2.id}"
        ]
      end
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
          collaborator,
          program1,
          product1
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
