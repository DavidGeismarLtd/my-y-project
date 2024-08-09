RSpec.shared_context 'register_collaborators_to_learning_item_context', shared_context: :metadata do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:organization) { create(:organization, account:) }
  let(:organization_id) { organization.id }
  let(:organization_owner) { create(:organization_owner, account:, organization:) }
  let(:organization_owner_id) { organization_owner.id }
  let(:collaborator1) { create(:collaborator, email: 'collab1@gmail.com', account:) }
  let(:collaborator2) { create(:collaborator, email: 'collab2@gmail.com', account:) }
  let(:collaborator_ids) { [collaborator1.id] }
  let(:product) { create(:product, account:) }
  let(:program) { create(:three_sixty_learning_program, account:) }
  let(:product_id) { product.id }
  let(:organization_id) { organization.id }
  let(:learning_item_global_id) { program.to_global_id.to_s }
  subject do
    Organizations::RegisterCollaboratorsToLearningItemService.call(
      organization_owner_id:,
      organization_id:,
      collaborator_ids:,
      product_id:,
      learning_item_global_id:
    )
  end
  before do
    allow(
      Organizations::CreateAndRegisterCollaboratorToLearningItemService
    ).to receive(:call).and_return(nil)

    allow(Organizations::RegisterCollaboratorsMailer).to receive(:with).and_return(
      double(
        recap: double(
          deliver_now: nil
        )
      )
    )
  end
end
