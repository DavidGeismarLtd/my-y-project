require 'rails_helper'

RSpec.describe IndividualLearners::CreateAndRegisterCollaboratorToLearningItemService do
  let(:collaborator_id) { 1 }
  let(:payment_transaction_id) { 1 }
  let(:locale) { 'fr' }
  let(:product_id) { 2 }
  let(:learning_item_global_id) { 'gid://yunoo/Program/63' }
  let(:organization_id) { 1 }
  let(:group_ids) do
    [1]
  end

  subject do
    IndividualLearners::CreateAndRegisterCollaboratorToLearningItemService.call(
      organization_id: organization_id,
      collaborator_id: customer_id,
      product_id: product_id,
      learning_item_global_id: learning_item_global_id,
      locale: locale,
      payment_transaction_id: payment_transaction_id
    )
  end

  context 'without groups' do
    it 'calls LmsUserCreationService' do
      allow(FindGroupIdsAutomationsService).to receive(:call).with(
        learning_item_global_ids: ['gid://yunoo/Program/63']
      ).and_return([])
      allow(LmsUserCreationService).to receive(:call).with(
        user_id: 1,
        locale: 'fr',
        group_ids: []
      ).and_return(nil)
      allow(RegisterCollaboratorToLearningItemService).to receive(:call).with(
        collaborator_id: 1,
        product_id: 2,
        learning_item_global_id: 'gid://yunoo/Program/63',
        organization_id: 1
      ).and_return(nil)
      subject
      expect(LmsUserCreationService).to receive(:call).with(
        user_id: 1,
        locale: 'fr',
        group_ids: []
      )
    end
  end

  #   context 'with groups' do
  #     it 'calls LmsUserCreationService with group params' do
  #       expect(LmsUserCreationService).to receive(:call).with(
  #         user_id: 1,
  #         groups: [ 1 ],
  #         locale: 'fr'
  #       )
  #     end
  #   end
  #
  #   it 'calls RegisterCustomerToLearningItemsService' do
  #     expect(RegisterCustomerToLearningItemsService).to receive(:call).with(
  #       customer_id: 1,
  #       product_learning_items: [{
  #         product_id: 2,
  #         learning_item_global_id: "gid://yunoo/Program/63"
  #       }],
  #       payment_transaction_id: 1
  #     )
  #   end
  # end
end
