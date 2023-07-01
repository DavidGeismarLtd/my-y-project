require 'rails_helper'

RSpec.describe Stripe::RefundProductService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:shop) { create(:shop, account:) }
    let(:customer) { create(:user, :customer, account:) }
    let(:product) { create(:product, account:, learning_item:) }
    let(:stripe_event) { create(:stripe_event, account:) }
    let(:author) { create(:author, account:) }
    let(:program) { create(:three_sixty_learning_program, author:, account:) }
    let(:learning_item) { create(:three_sixty_learning_session, account:, program:) }
    let(:payment_transaction) do
      create(:payment_transaction, account:, stripe_event:, user: customer, shop:)
    end
    let(:user_locale) { :en }
    let(:program) { create(:three_sixty_learning_program, account:) }

    subject do
      Stripe::RefundProductService.call(
        user: customer,
        learning_item:,
        payment_transaction:,
        product:
      )
    end
    before do
      I18n.locale = :fr
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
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
      expect(refund.three_sixty_learning_session).to eq(learning_item)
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
