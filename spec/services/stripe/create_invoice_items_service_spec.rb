# spec/services/stripe/invoices/create_invoice_items_service_spec.rb

require 'rails_helper'

RSpec.describe Stripe::Invoices::CreateInvoiceItemsService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, :with_billing_detail, account:) }
  let(:invoice) { create(:invoice, user:, account:, billable: organization) }
  let(:product) { create(:product, account:, stripe_test_price_id: 'test_price_id') }
  let!(:invoice_item) { create(:line_item, account:, line_itemable: invoice, product:, quantity: 2) }
  let(:stripe_mode) { 'test' }
  let(:stripe_invoice) { double('Stripe::Invoice', id: 'stripe_invoice_id', customer: 'stripe_customer_id') }

  subject { described_class.new(invoice:, stripe_invoice:, stripe_mode:) }

  before do
    allow(Stripe::InvoiceItem).to receive(:create).and_return(true)
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.invoice).to eq(invoice)
      expect(subject.stripe_invoice).to eq(stripe_invoice)
      expect(subject.stripe_mode).to eq(stripe_mode)
      expect(subject.account).to eq(account)
    end
  end

  describe '#call' do
    context 'when all products have stripe information' do
      it 'creates stripe invoice items' do
        expect(Stripe::InvoiceItem).to receive(:create).with(
          hash_including(customer: 'stripe_customer_id', price: 'test_price_id', quantity: 2,
                         invoice: 'stripe_invoice_id'),
          any_args
        )
        subject.call
      end
    end

    context 'when a product is missing stripe information' do
      before do
        product.update(stripe_test_price_id: nil)
      end

      it 'raises MissingStripeInformationForProduct' do
        expect do
          subject.call
        end.to raise_error(Stripe::MissingStripeInformationForProduct,
                           "#{product.yunoo_title} - #{product.id} is missing stripe data to generate line_itemable")
      end
    end
  end

  describe '#create_stripe_invoice_item' do
    it 'calls Stripe::InvoiceItem.create with correct parameters' do
      expect(Stripe::InvoiceItem).to receive(:create).with(
        hash_including(customer: 'stripe_customer_id', price: 'test_price_id', quantity: 2,
                       invoice: 'stripe_invoice_id'),
        any_args
      )
      subject.send(:create_stripe_invoice_item, invoice_item)
    end
  end

  describe '#invoice_item_params' do
    it 'returns the correct invoice item parameters' do
      params = subject.send(:invoice_item_params, invoice_item)
      expect(params).to include(customer: 'stripe_customer_id', price: 'test_price_id', quantity: 2,
                                invoice: 'stripe_invoice_id')
    end
  end

  describe '#stripe_price_for' do
    context 'when product has stripe price' do
      it 'returns the stripe price id' do
        price_id = subject.send(:stripe_price_for, invoice_item)
        expect(price_id).to eq('test_price_id')
      end
    end

    context 'when product is missing stripe price' do
      before do
        product.update(stripe_test_price_id: nil)
      end

      it 'raises MissingStripeInformationForProduct' do
        expect do
          subject.send(:stripe_price_for, invoice_item)
        end.to raise_error(Stripe::MissingStripeInformationForProduct,
                           "#{product.yunoo_title} - #{product.id} is missing stripe data to generate line_itemable")
      end
    end
  end
end
