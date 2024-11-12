# spec/services/paystack/invoices/build_params_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::Invoices::BuildParamsService do
  let(:invoice) { instance_double('Invoice', account:, user:, line_items:, billable:) }
  let(:account) { instance_double('Account', id: 1, default_currency_code: 'USD') }
  let(:user) { instance_double('User', id: 42) }
  let(:billable) { instance_double('Organization') }
  let(:paystack_mode) { 'test' }
  let(:line_items) { [line_item1, line_item2] }
  let(:line_item1) { instance_double('LineItem', product_id: 1, quantity: 2) }
  let(:line_item2) { instance_double('LineItem', product_id: 2, quantity: 1) }
  let(:product1) { instance_double('Product', id: 1, yunoo_title: 'Product 1', default_price_without_tax_cents: 1000) }
  let(:product2) { instance_double('Product', id: 2, yunoo_title: 'Product 2', default_price_without_tax_cents: 2000) }
  let(:paystack_customer_id) { 'paystack_customer_123' }
  let(:product_metadata) { [{ product_id: 1 }, { product_id: 2 }] }

  subject(:service_call) { described_class.call(invoice:, paystack_mode:) }

  before do
    allow(::Product).to receive(:find).with(1).and_return(product1)
    allow(::Product).to receive(:find).with(2).and_return(product2)
    allow(::Paystack::FindOrCreateCustomerService).to receive(:call).and_return(paystack_customer_id)
    allow(::Paystack::BuildProductsMetadataService).to receive(:call).and_return(product_metadata)
  end

  describe '#call' do
    it 'returns the correct params for Paystack invoice' do
      expect(service_call).to eq(
        {
          customer: paystack_customer_id,
          metadata: {
            account_id: 1,
            user_locale: I18n.locale,
            user_id: 42,
            products: product_metadata
          },
          currency: 'USD',
          line_items: [
            { name: 'Product 1', amount: 1000, quantity: 2 },
            { name: 'Product 2', amount: 2000, quantity: 1 }
          ]
        }
      )
    end

    it 'finds or creates the Paystack customer' do
      service_call
      expect(::Paystack::FindOrCreateCustomerService).to have_received(:call).with(
        billable:,
        paystack_mode:
      )
    end

    it 'builds the correct metadata' do
      service_call
      expect(::Paystack::BuildProductsMetadataService).to have_received(:call).with(
        line_itemable: invoice,
        paystack_mode:
      )
    end

    it 'builds correct line items for the invoice' do
      service_call
      expect(::Product).to have_received(:find).with(1)
      expect(::Product).to have_received(:find).with(2)
    end
  end
end
