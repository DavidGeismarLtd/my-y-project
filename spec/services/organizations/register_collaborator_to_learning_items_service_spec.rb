require 'rails_helper'

RSpec.describe Organizations::RegisterCollaboratorToLearningItemsService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:organization) { create(:organization, account:) }
  let(:organization_owner) { create(:organization_owner, account:, organization:) }
  let(:collaborator) { create(:collaborator, account:) }
  let(:product1) { create(:product, account:) }
  let(:product2) { create(:product, account:) }
  let(:program1) { create(:three_sixty_learning_program, account:) }
  let(:program2) { create(:three_sixty_learning_program, account:) }
  let(:learning_item_global_product_ids) do
    [
      "#{program1.to_global_id}-#{product1.id}"
    ]
  end
  subject do
    Organizations::RegisterCollaboratorToLearningItemsService.call(
      organization:,
      collaborator:,
      organization_owner:,
      learning_item_global_product_ids:
    )
  end

  context 'when success' do
    context 'with one learning_item_product' do
      it 'calls CreateAndRegisterCollaboratorToLearningItemService with correct arg once' do
        expect(
          Organizations::CreateAndRegisterCollaboratorToLearningItemService
        ).to receive(:call).with({
                                   organization:,
                                   collaborator:,
                                   product: product1,
                                   learning_item: program1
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

        allow(Organizations::RegisterCollaboratorsMailer).to receive(:with).and_return(
          double(
            recap: double(
              deliver_now: nil
            )
          )
        )

        expect(Organizations::RegisterCollaboratorsMailer).to receive(:with).with({
                                                                                    organization_owner:,
                                                                                    errors: [error],
                                                                                    successes: []
                                                                                  })
        subject
      end
    end
  end
end
