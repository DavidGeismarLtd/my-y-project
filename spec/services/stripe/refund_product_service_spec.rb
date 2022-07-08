require 'rails_helper'

RSpec.describe Stripe::RefundProductService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, :with_fr_language) }
    let(:shop) { create(:shop, account: account) }
    let(:customer) { create(:user, :customer, account: account) }
    let(:product) { create(:product, account: account, learning_item: learning_item) }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:author) { create(:author, account: account) }
    let(:program) { create(:program, author: author, account: account) }
    let(:learning_item) { create(:session, account: account, program: program) }
    let(:payment_transaction) do
      create(:payment_transaction, account: account, stripe_event: stripe_event, user: customer, shop: shop)
    end
    let(:user_locale) { :en }
    let(:program) { create(:program, account: account) }

    subject do
      Stripe::RefundProductService.call(
        user_id: customer.id,
        learning_item_global_id: learning_item.to_global_id.to_s,
        payment_transaction_id: payment_transaction.id,
        product_id: product.id
      )
    end
    before do
      I18n.locale = :fr
      allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(nil)
      allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(nil)
      allow(Stripe::Refund).to receive(:create).and_return({
                                                             name: 'heyeyeyey'
                                                           })
      allow(RefundCustomerMailer).to receive(:with).and_return(
        OpenStruct.new(
          recap: OpenStruct.new(
            deliver: nil
          )
        )
      )
    end
    it 'creates a new refund' do
      subject
      refund = Refund.last
      expect(refund.user).to eq(customer)
      expect(refund.session).to eq(learning_item)
      expect(refund.product).to eq(product)
      expect(refund.payment_transaction).to eq(payment_transaction)
      expect(refund.stripe_refund).to eq({
                                           'name' => 'heyeyeyey'
                                         })
    end

    it 'calls the refund mailer with a refund' do
      expect(RefundCustomerMailer).to receive(:with)
      subject
    end
  end
end
