require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.shared_context 'direct_buy_context', shared_context: :metadata do
  include_context 'basic_account_context'
  include_context 'features_base_context'
  let(:customer) do
    create(:user, :customer, account:)
  end

  let(:stripe_price_id) { 'price_1M9QlxAR2BXLFdw0iCX3ubNU' }
  let(:stripe_product_id) { 'prod_MtDCZaKFGS4Erv' }
  let(:stripe_checkout_mode) { 'payment' }
  let(:price_recurring_interval) { 'month' }
  let(:product) do
    create(
      :product,
      :published,
      stripe_test_price_id: stripe_price_id,
      stripe_payment_mode: 'test',
      stripe_test_product_id: stripe_product_id,
      stripe_checkout_mode:,
      price_recurring_interval:,
      learning_item:,
      account:
    )
  end

  let(:lms_session) do
    OpenStruct.new(
      hasUserLimit: false
    )
  end
  before do
    allow_any_instance_of(Learning360::Client).to receive(:get_session).and_return(lms_session)
    allow_any_instance_of(Learning360::Client).to receive(:get_user).and_return(nil)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(true)
    allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(true)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(true)
    sign_in customer
    visit product_path(subdomain: 'subdomain', id: product.id)
  end
end
