require 'rails_helper'

RSpec.describe HandleProductsService do
  describe '.call' do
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
    Stripe::Checkout::Session.retrieve(
      { id: 'cs_live_b1qicMsyzcBiKn4l0B547AcXI9BmvB97BhdNuvXkWsifBW7vWPB2t972nl',
        expand: %w[line_items.data.price.product customer payment_intent
                   line_items.data.discounts] }, { stripe_account: 'acct_1JtUdX2HqMLaRN4C' }
    )

    subject do
      HandleProductsService.call(
        user: customer,
        products: products_learning_items,
        payment_transaction: payment_transaction
      )
    end
    before do
      allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(nil)
    end

    context 'with one product' do
      let(:product) { create(:product, learning_item: program, account: account) }
      let(:products_learning_items) do
        [
          product_id: product.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        ]
      end
      it 'calls item registration service once' do
        expect(LmsItemRegistrationService).to receive(:call).once.with(
          user: customer,
          learning_item_global_id: open_session_for_program.to_global_id.to_s,
          product_id: product.id,
          payment_transaction: payment_transaction
        )
        subject
      end
    end
    context 'with two products' do
      let(:product_1) { create(:product, learning_item: program, account: account) }
      let(:product_2) { create(:product, learning_item: program, account: account) }
      let(:products_learning_items) do
        [{
          product_id: product_1.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }, {
          product_id: product_2.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }]
      end
      it 'calls item registration service twice' do
        expect(LmsItemRegistrationService).to receive(:call).twice
        subject
      end
    end

    context 'with one product associated to a group' do
      let(:product_group) { create(:product, learning_item: group, account: account) }
      let(:products_learning_items) do
        [{
          product_id: product_group.id,
          learning_item_global_id: group.to_global_id.to_s
        }]
      end
      it 'calls item registration service with the right group item_global_id' do
        expect(LmsItemRegistrationService).to receive(:call).with({
                                                                    learning_item_global_id: group.to_global_id.to_s,
                                                                    user: customer,
                                                                    product_id: product_group.id,
                                                                    payment_transaction: payment_transaction
                                                                  })
        subject
      end
    end
    context 'with one product associated to a program' do
      let(:product_program) { create(:product, learning_item: program, account: account) }
      let(:products_learning_items) do
        [{
          product_id: product_program.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }]
      end
      it 'calls item registration service with the right session item_global_id' do
        expect(LmsItemRegistrationService).to receive(:call).with({
                                                                    learning_item_global_id: open_session_for_program.to_global_id.to_s,
                                                                    user: customer,
                                                                    product_id: product_program.id,
                                                                    payment_transaction: payment_transaction
                                                                  })
        subject
      end
    end
    context 'with one product associated to a session' do
      let(:product_session) { create(:product, learning_item: session, account: account) }
      let(:products_learning_items) do
        [{
          product_id: product_session.id,
          learning_item_global_id: session.to_global_id.to_s
        }]
      end
      it 'calls item registration service with the right session item_global_id' do
        expect(LmsItemRegistrationService).to receive(:call).with({
                                                                    learning_item_global_id: session.to_global_id.to_s,
                                                                    user: customer,
                                                                    product_id: product_session.id,
                                                                    payment_transaction: payment_transaction
                                                                  })
        subject
      end
    end

    context 'with a product with a deactivation user date' do
      let(:product) { create(:product, learning_item: program, account: account) }
      let(:products_learning_items) do
        [{
          product_id: product.id,
          learning_item_global_id: open_session_for_program.to_global_id.to_s
        }]
      end
      it 'calls update user with the right deactivation date' do
        allow(LmsItemRegistrationService).to receive(:call).and_return(nil)
        expect_any_instance_of(Learning360::Client).to receive(:update_user).with('random_360_id',
                                                                                  { toDeactivateAt: (Date.today + 30.days).strftime('%Y-%m-%d') })
        subject
      end
    end
  end
end
