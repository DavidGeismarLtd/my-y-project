RSpec.shared_context 'create_collaborator_context', shared_context: :metadata do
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
      'email' => 'dageismar@gmail.com',
      'first_name' => 'David',
      'last_name' => 'GEISMAR',
      'automatic_deletion' => automatic_deletion
    }
  end

  let(:create_collaborator_on_lms_from_import) { false }
  let(:automatic_deletion) { nil }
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
end
