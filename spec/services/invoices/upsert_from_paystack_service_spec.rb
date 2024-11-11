# spec/services/invoices/upsert_from_paystack_service_spec.rb
require 'rails_helper'

RSpec.describe Invoices::UpsertFromPaystackService do
  let(:paystack_invoice_id) { 'paystack_invoice_123' }
  let(:livemode) { true }
  let(:originator) { instance_double('User', user_id: 1) }
  let(:account) { instance_double('Account') }
  let(:global_config) { instance_double('GlobalConfig', account:) }
  let(:paystack_invoice) do
    instance_double('PaystackInvoice',
                    id: 'paystack_invoice_123',
                    pdf_url: 'https://example.com/invoice.pdf',
                    currency: 'USD',
                    invoice_number: 'INV-123',
                    status: 'paid',
                    amount: 1000,
                    discount: 100,
                    customer: {
                      'id' => 'customer_456',
                      'email' => 'customer@example.com',
                      'first_name' => 'John',
                      'last_name' => 'Doe',
                      'metadata' => { 'address' => paystack_invoice_address }
                    },
                    line_items: [])
  end
  let(:paystack_invoice_address) do
    {
      'city' => 'New York',
      'country' => 'US',
      'line1' => '123 Main St',
      'line2' => 'Apt 4B',
      'postal_code' => '10001'
    }
  end

  subject(:service_call) do
    described_class.call(
      paystack_invoice_id:,
      livemode:,
      originator:
    )
  end

  before do
    allow(::Paystack::ClientService).to receive(:call).and_return(paystack_client)
    allow(paystack_client).to receive(:retrieve_payment_request).with(paystack_invoice_id).and_return(paystack_invoice)
    allow(ActsAsTenant).to receive(:without_tenant).and_yield
    allow(originator).to receive(:account).and_return(account)
    allow(account).to receive(:global_config).and_return(global_config)
    allow(Invoice).to receive(:find_or_initialize_by).and_return(invoice)
    allow(invoice).to receive(:save!)
    allow(invoice).to receive_message_chain(:pdf_record, :attach)
    allow(::Yunoo::CreateInvoiceService).to receive(:call)
  end

  let(:paystack_client) { instance_double('Paystack::ClientService') }
  let(:invoice) { instance_double('Invoice', pdf_record: double('PDFRecord')) }

  context 'when the service is called' do
    it 'fetches the paystack invoice using the client' do
      service_call
      expect(paystack_client).to have_received(:retrieve_payment_request).with(paystack_invoice_id)
    end

    it 'creates or updates an invoice record with attributes from paystack invoice' do
      expect(Invoice).to receive(:find_or_initialize_by).with(paystack_invoice_id: paystack_invoice.id)
      service_call

      expect(invoice).to have_received(:assign_attributes).with(hash_including(
                                                                  paystack_data: paystack_invoice,
                                                                  originator:,
                                                                  account_id: account.id,
                                                                  currency: 'USD',
                                                                  number: 'INV-123',
                                                                  status: 'paid',
                                                                  total_without_tax_cents: 1000,
                                                                  total_with_tax_cents: 1000,
                                                                  total_tax_cents: 0,
                                                                  total_discount_cents: 100,
                                                                  from_company_name: global_config.billing_details_company_name,
                                                                  to_email: 'customer@example.com',
                                                                  to_full_name: 'John Doe'
                                                                ))
    end

    it 'attaches PDF if a pdf_url is present on the paystack invoice' do
      service_call
      expect(invoice.pdf_record).to have_received(:attach)
    end

    context 'when pdf_url is missing' do
      before { allow(paystack_invoice).to receive(:pdf_url).and_return(nil) }

      it 'calls Yunoo::CreateInvoiceService' do
        service_call
        expect(::Yunoo::CreateInvoiceService).to have_received(:call).with(invoice)
      end
    end

    context 'when invoice address is available' do
      it 'assigns address attributes to the invoice' do
        service_call
        expect(invoice).to have_received(:assign_attributes).with(hash_including(
                                                                    to_city: 'New York',
                                                                    to_country: 'US',
                                                                    to_line_1: '123 Main St',
                                                                    to_line_2: 'Apt 4B',
                                                                    to_postal_code: '10001'
                                                                  ))
      end
    end
  end

  context 'when no billable object is found' do
    before do
      allow(User).to receive(:find_by).and_return(nil)
      allow(Organization).to receive(:find_by).and_return(nil)
    end

    it 'raises an ActiveRecord::RecordNotFound error' do
      expect { service_call }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
