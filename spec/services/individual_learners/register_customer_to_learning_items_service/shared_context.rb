RSpec.shared_context 'register_customer_to_learning_items_context', shared_context: :metadata do
  let(:account) { create(:account, :with_global_config, :with_fr_language) }
  let(:shop) { create(:shop, account: account) }
  let(:customer) { create(:user, learning_360_id: 'random_360_id', account: account) }
  let(:author) { create(:author, account: account) }
  let(:program) { create(:program, :unique, account: account, author: author) }
  let!(:open_session_for_program) do
    create(:session, :with_future_start_date_and_end_date, program: program, account: account)
  end
  let(:session) { create(:session, program: program, account: account) }
  let(:group) { create(:group, account: account) }
  # let(:products_learning_items) { products_learning_items }
  let(:stripe_event) { create(:stripe_event, account: account) }
  let(:payment_transaction) do
    create(:payment_transaction, account: account, stripe_event: stripe_event, user: customer, shop: shop)
  end
  subject do
    IndividualLearners::RegisterCustomerToLearningItemsService.call(
      customer: customer,
      products_learning_items: products_learning_items,
      payment_transaction: payment_transaction
    )
  end
  before do
    allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(nil)
  end
end
