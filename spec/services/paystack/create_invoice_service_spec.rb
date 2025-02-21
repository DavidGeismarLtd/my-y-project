# spec/services/paystack/create_invoice_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::CreateInvoiceService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_usd) }
  let(:user) { create(:user, account:) }
  let(:invoice) { create(:invoice, account:, user:) }
  let(:service) { described_class.new(invoice:) }

  before do
    allow(Paystack::PaymentModeService).to receive(:call).and_return('test')
    allow(::Invoices::UpsertFromPaystackService).to receive(:call).with(paystack_invoice_id: '1234',
                                                                        originator: invoice, livemode: false).and_return(nil)
    allow(::Paystack::Invoices::BuildParamsService).to receive(:call).with(invoice:,
                                                                           paystack_mode: 'test').and_return({})
    allow_any_instance_of(Paystack::Client).to receive(:create_payment_request).and_return(double(id: '1234'))
  end
  it 'creates an invoice on paystack' do
    expect_any_instance_of(Paystack::Client).to receive(:create_payment_request).with({})
    service.call
  end

  it 'updates the invoice with paystack invoice id' do
    expect(invoice).to receive(:update).with(paystack_invoice_id: '1234')
    service.call
  end

  it 'upserts the invoice from paystack' do
    expect(::Invoices::UpsertFromPaystackService).to receive(:call).with(
      paystack_invoice_id: '1234',
      originator: invoice,
      livemode: false
    )
    service.call
  end

  it 'broadcasts the invoice' do
    expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).with(
      "invoice_#{invoice.id}",
      target: "invoice_details_#{invoice.id}",
      partial: 'invoices/details',
      locals: { invoice:, account:}
    )
    service.call
  end
end
