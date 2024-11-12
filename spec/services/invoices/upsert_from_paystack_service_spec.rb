# # spec/services/invoices/upsert_from_paystack_service_spec.rb
# require 'rails_helper'

# RSpec.describe Invoices::UpsertFromPaystackService do
#   let(:account) { create(:account, :with_global_config, :with_default_currency_usd) }
#   let(:paystack_invoice) { double(id: '1234', customer: { 'id': "123"}, currency: 'USD', invoice_number: 'INV-1234', status: 'paid', amount: 1000, discount: 0, pdf_url: 'http://example.com') }
#   let(:paystack_invoice_address) { { 'city' => 'Lagos', 'country' => 'Nigeria', 'line1' => '1, Example Street', 'line2' => 'Example Area', 'postal_code' => '100001' } }
#   let(:originator) { create(:payment_transaction, account:) }
#   let(:user) { create(:user, account:, paystack_test_customer_id: '123') }
#   let(:service) { described_class.new(paystack_invoice_id: '1234', livemode: false) }

#   before do
#     allow_any_instance_of(Paystack::Client).to receive(:retrieve_payment_request).and_return(paystack_invoice)
#   end

#   context 'when paystack invoice has pdf' do
#     allow(paystack_invoice).to receive(:pdf_url).and_return('http://example.com')

#     it 'attaches the pdf to the invoice' do
#       expect
#     end
#   end

#   context 'when paystack invoice doesnt have pdf' do

#     allow(paystack_invoice).to receive(:pdf_url).and_return(nil)
#     it 'creates a pdf with the yunoo service' do
#       expect(Yunoo::CreatePdfService).to receive(:call).with(instance_of(Invoice))
#     end
#   end

#   context 'when invoice doesnt exist for the paystack invoice id' do

#     it 'creates a new invoice' do
#       expect {
#         service.call
#       }.to change(Invoice, :count).by(1)
#     end
#   end

#   context 'when invoice exists for the paystack invoice id' do
#     let!(:invoice) { create(:invoice, account:, paystack_invoice_id: '1234') }
#     it 'updates the existing invoice' do
#       expect { service.call }.to change { invoice.reload.updated_at }
#     end
#   end
# end
