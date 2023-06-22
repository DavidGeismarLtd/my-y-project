RSpec.shared_context 'register_collaborator_to_learning_item_context', shared_context: :metadata do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:organization) { create(:organization, account:) }
  let(:collaborator) { create(:collaborator, account:) }
  let(:product) { create(:product, account:) }
  let(:program) { create(:three_sixty_learning_program, account:) }

  subject do
    Organizations::RegisterCollaboratorToLearningItemService.call(
      organization:,
      collaborator:,
      product:,
      learning_item: program
    )
  end

  def mock_add_user_to_learning_item_on_lms
    allow_any_instance_of(Registration).to receive(:add_user_to_learning_item_on_lms).and_return(nil)
  end

  def mock_consideration_for_operation_service(return_value)
    allow(Organizations::FetchConsiderationForOperationService).to receive(:call).with({
                                                                                         product:,
                                                                                         organization:,
                                                                                         learning_item: program,
                                                                                         collaborator:
                                                                                       }).and_return(
                                                                                         return_value
                                                                                       )
  end
end
