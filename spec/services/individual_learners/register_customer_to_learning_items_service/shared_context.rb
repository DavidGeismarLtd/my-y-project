RSpec.shared_context 'register_customer_to_learning_items_context', shared_context: :metadata do
  let(:account) { create(:account, :with_global_config, :with_fr_language, lms_type:) }
  let(:lms_type) { 'three_sixty_learning' }
  let(:shop) { create(:shop, account:) }
  let(:customer) { create(:user, lms_id: 'random_360_id', account:) }
  let(:author) { create(:author, account:) }
  let(:program) { create(:program, account:, author:) }
  let!(:open_session_for_program) do
    create(:session, :with_future_start_date_and_end_date, program:, account:)
  end
  let(:session) { create(:session, program:, account:) }
  let(:group) { create(:group, account:) }
  # let(:products_learning_items) { products_learning_items }
  let(:stripe_event) { create(:stripe_event, account:) }
  let(:payment_transaction) do
    create(:payment_transaction, account:, stripe_event:, user: customer, shop:)
  end
  subject do
    IndividualLearners::RegisterCustomerToLearningItemsService.call(
      customer:,
      products_learning_items:,
      payment_transaction:
    )
  end
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(nil)
  end
end
