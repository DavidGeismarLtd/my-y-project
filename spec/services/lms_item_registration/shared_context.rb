RSpec.shared_context 'lms_item_registration_shared_context', shared_context: :metadata do
  I18n.locale = :fr
  let(:account) { create(:account, :with_global_config, :with_fr_language) }
  let(:shop) { create(:shop, account: account) }
  let(:customer) { create(:user, :customer, account: account) }
  let(:product) { create(:product, account: account, learning_item: learning_item) }
  let(:stripe_event) { create(:stripe_event, account: account) }
  let(:payment_transaction) do
    create(:payment_transaction, account: account, stripe_event: stripe_event, user: customer, shop: shop)
  end
  let(:user_locale) { :en }
  let(:program) { create(:program, account: account) }

  subject do
    LmsItemRegistrationService.call(
      user_id: customer.id,
      learning_item_global_id: learning_item.to_global_id.to_s,
      payment_transaction_id: payment_transaction.id,
      product_id: product.id
    )
  end
  before do
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(nil)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(nil)
  end
end
