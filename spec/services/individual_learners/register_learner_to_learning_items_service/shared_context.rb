RSpec.shared_context 'register_learner_to_learning_items_context', shared_context: :metadata do
  let(:lms_type) { 'three_sixty_learning' }
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, lms_type:)
  end
  let(:shop) { create(:shop, account:) }
  let(:learner) { create(:user, lms_id: 'random_360_id', account:) }
  let(:author) { create(:author, account:) }
  let(:program) { create(:three_sixty_learning_program, account:, author:) }
  let!(:open_session_for_program) do
    create(:three_sixty_learning_session, :with_future_start_date_and_end_date, program:, account:)
  end
  let(:session) { create(:three_sixty_learning_session, program:, account:) }
  let(:group) { create(:three_sixty_learning_group, account:) }
  # let(:products_learning_items) { products_learning_items }
  let(:stripe_event) { create(:stripe_event, account:) }
  let(:payment_transaction) do
    create(:payment_transaction, account:, stripe_event:, user: learner, shop:)
  end
  subject do
    IndividualLearners::RegisterLearnerToLearningItemsService.call(
      invoice: nil,
      learner:,
      products_learning_items:,
      payment_transaction:
    )
  end
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(nil)
  end
end
