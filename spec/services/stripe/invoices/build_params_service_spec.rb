# spec/services/stripe/invoices/build_params_service_spec.rb

require 'rails_helper'

RSpec.describe Stripe::Invoices::BuildParamsService, type: :service do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, account:) }
  let(:billable) { organization }
  let(:billing_detail) { create(:billing_detail, billable:) }
  let(:invoice) { create(:invoice, user:, account:, billable:) }
  let(:stripe_mode) { 'test' }
  let(:stripe_customer_id) { 'cus_12345' }

  subject { described_class.new(invoice:, stripe_mode:) }

  before do
    allow(Stripe::FindOrCreateCustomerService).to receive(:call).and_return(stripe_customer_id)
    allow(::Stripe::BuildProductsMetadataService).to receive(:call).and_return('product_metadata')
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.invoice).to eq(invoice)
      expect(subject.account).to eq(account)
      expect(subject.stripe_mode).to eq(stripe_mode)
    end
  end

  describe '#call' do
    it 'returns the correct params for Stripe invoice' do
      params = subject.call
      expect(params).to include(
        customer: stripe_customer_id,
        pending_invoice_items_behavior: 'exclude',
        metadata: {
          account_id: invoice.account.id,
          user_locale: I18n.locale,
          user_id: invoice.user.id,
          products: 'product_metadata'
        },
        currency: 'EUR'
      )
    end
  end

  describe '#build_metadata' do
    it 'returns the correct metadata' do
      metadata = subject.send(:build_metadata)
      expect(metadata).to include(
        account_id: invoice.account.id,
        user_locale: I18n.locale,
        user_id: invoice.user.id,
        products: 'product_metadata'
      )
    end
  end

  describe '#find_or_create_stripe_customer' do
    it 'calls the FindOrCreateCustomerService with correct parameters' do
      expect(Stripe::FindOrCreateCustomerService).to receive(:call).with(
        billing_detail: invoice.billable.billing_detail,
        billable: invoice.billable,
        stripe_mode:
      ).and_return(stripe_customer_id)
      subject.send(:find_or_create_stripe_customer)
    end
  end
end
