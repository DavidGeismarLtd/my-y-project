RSpec.shared_context 'lms_item_registration_shared_context', shared_context: :metadata do
  I18n.locale = :fr
  let(:account) { create(:account, :with_global_config, :with_fr_language) }
  let(:shop) { create(:shop, account: account) }
  let(:customer) { create(:user, :customer, account: account) }
  let(:product) { create(:product, account: account, learning_item: learning_item) }
  let(:stripe_event) { create(:stripe_event, account: account) }
  let(:user_locale) { :en }
  let(:payment_transaction) { nil }
  let(:program) { create(:program, account: account) }

  subject do
    IndividualLearners::RegisterCustomerToLearningItemService.call(
      customer: customer,
      learning_item: learning_item,
      payment_transaction: payment_transaction,
      product: product
    )
  end
  before do
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(nil)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(nil)
  end
end
