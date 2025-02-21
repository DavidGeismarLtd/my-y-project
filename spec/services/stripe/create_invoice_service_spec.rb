# spec/services/stripe/create_invoice_service_spec.rb

require 'rails_helper'

RSpec.describe Stripe::CreateInvoiceService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, :with_billing_detail, account:) }
  let(:invoice) { create(:invoice, user:, account:, billable: organization) }
  let(:product) { create(:product, account:, stripe_test_price_id: 'test_price_id') }
  let!(:line_item) { create(:line_item, account:, line_itemable: invoice, product:, quantity: 2) }
  let(:stripe_invoice) { double('Stripe::Invoice', id: 'stripe_invoice_id', customer: 'stripe_customer_id') }
  let(:stripe_mode) { 'test' }

  subject { described_class.new(invoice:) }

  before do
    allow(Stripe::Invoice).to receive(:create).and_return(stripe_invoice)
    allow(Stripe::Invoices::CreateInvoiceItemsService).to receive(:call)
    allow(Stripe::Invoice).to receive(:finalize_invoice).and_return(true)
    allow(::Invoices::UpsertFromStripeService).to receive(:call)
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
    allow(Stripe::PaymentModeService).to receive(:call).and_return(stripe_mode)
    allow(::Stripe::Invoices::BuildParamsService).to receive(:call).and_return({})
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.invoice).to eq(invoice)
      expect(subject.account).to eq(account)
    end
  end

  describe '#call' do
    it 'creates a stripe invoice' do
      expect(Stripe::Invoice).to receive(:create).with(any_args)
      subject.call
    end

    it 'calls CreateInvoiceItemsService' do
      expect(Stripe::Invoices::CreateInvoiceItemsService).to receive(:call).with(
        invoice:,
        stripe_invoice:,
        stripe_mode:
      )
      subject.call
    end

    it 'finalizes the stripe invoice' do
      expect(Stripe::Invoice).to receive(:finalize_invoice).with('stripe_invoice_id', {}, any_args)
      subject.call
    end

    it 'updates the invoice with stripe_invoice_id' do
      subject.call
      expect(invoice.reload.stripe_invoice_id).to eq('stripe_invoice_id')
    end

    it 'calls UpsertFromStripeService' do
      expect(::Invoices::UpsertFromStripeService).to receive(:call).with(
        stripe_invoice_id: 'stripe_invoice_id',
        originator: invoice,
        livemode: false
      )
      subject.call
    end

    it 'broadcasts the invoice' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).with(
        "invoice_#{invoice.id}",
        target: "invoice_details_#{invoice.id}",
        partial: 'invoices/details',
        locals: { invoice:, account: }
      )
      subject.call
    end
  end

  describe '#finalize_stripe_invoice' do
    it 'calls Stripe::Invoice.finalize_invoice with correct parameters' do
      expect(Stripe::Invoice).to receive(:finalize_invoice).with('stripe_invoice_id', {}, any_args)
      subject.send(:finalize_stripe_invoice, stripe_invoice)
    end
  end

  describe '#broadcast_invoice' do
    it 'calls Turbo::StreamsChannel.broadcast_replace_to with correct parameters' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).with(
        "invoice_#{invoice.id}",
        target: "invoice_details_#{invoice.id}",
        partial: 'invoices/details',
        locals: { invoice:, account: }
      )
      subject.send(:broadcast_invoice, invoice)
    end
  end

  describe '#stripe_invoice_params' do
    it 'calls BuildParamsService with correct parameters' do
      expect(::Stripe::Invoices::BuildParamsService).to receive(:call).with(invoice:, stripe_mode:)
      subject.send(:stripe_invoice_params)
    end
  end

  describe '#stripe_mode' do
    it 'calls PaymentModeService with correct parameters' do
      expect(Stripe::PaymentModeService).to receive(:call).with(subject.send(:products)).and_return('test')
      subject.send(:stripe_mode)
    end
  end
end
