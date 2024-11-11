# spec/services/paystack/create_invoice_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::CreateInvoiceService do
  let(:invoice) { instance_double('Invoice', id: 1, account:, line_items:) }
  let(:account) { instance_double('Account') }
  let(:paystack_client) { instance_double('Paystack::ClientService') }
  let(:paystack_invoice) { instance_double('PaystackInvoice', id: 'paystack_invoice_123') }
  let(:line_items) { [line_item1, line_item2] }
  let(:line_item1) { instance_double('LineItem', product_id: 1) }
  let(:line_item2) { instance_double('LineItem', product_id: 2) }
  let(:product1) { instance_double('Product', id: 1) }
  let(:product2) { instance_double('Product', id: 2) }

  subject(:service_call) { described_class.call(invoice:) }

  before do
    allow(::Paystack::ClientService).to receive(:call).with(account, 'test').and_return(paystack_client)
    allow(paystack_client).to receive(:create_payment_request).and_return(paystack_invoice)

    allow(::Invoices::UpsertFromPaystackService).to receive(:call)
    allow(::Paystack::Invoices::BuildParamsService).to receive(:call).and_return({ some: 'params' })
    allow(::Paystack::PaymentModeService).to receive(:call).and_return('test')

    allow(invoice).to receive(:update)
    allow(invoice).to receive(:reload)

    allow(Product).to receive(:find).with([1, 2]).and_return([product1, product2])
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
  end

  describe '#call' do
    it 'creates a payment request via Paystack client' do
      service_call
      expect(paystack_client).to have_received(:create_payment_request).with({ some: 'params' })
    end

    it 'updates the invoice with Paystack invoice ID' do
      service_call
      expect(invoice).to have_received(:update).with(paystack_invoice_id: 'paystack_invoice_123')
    end

    it 'calls UpsertFromPaystackService with the correct parameters' do
      service_call
      expect(::Invoices::UpsertFromPaystackService).to have_received(:call).with(
        paystack_invoice_id: 'paystack_invoice_123',
        originator: invoice,
        livemode: false
      )
    end

    it 'reloads the invoice' do
      service_call
      expect(invoice).to have_received(:reload)
    end

    it 'broadcasts the updated invoice' do
      service_call
      expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
        "invoice_#{invoice.id}",
        target: "invoice_details_#{invoice.id}",
        partial: 'invoices/details',
        locals: { invoice: }
      )
    end
  end

  describe 'helper methods' do
    it 'fetches products for the invoice' do
      service_call
      expect(Product).to have_received(:find).with([1, 2])
    end

    it 'generates Paystack invoice params' do
      service_call
      expect(::Paystack::Invoices::BuildParamsService).to have_received(:call).with(
        invoice:, paystack_mode: 'test'
      )
    end

    it 'determines Paystack mode using PaymentModeService' do
      service_call
      expect(::Paystack::PaymentModeService).to have_received(:call).with([product1, product2])
    end
  end
end
