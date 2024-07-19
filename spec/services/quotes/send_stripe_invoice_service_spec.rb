# spec/services/quotes/send_stripe_invoice_service_spec.rb

require 'rails_helper'

RSpec.describe Quotes::SendStripeInvoiceService, type: :service do
  let(:stripe_invoice_id) { 'inv_123' }
  let(:stripe_account_api_key) { 'sk_test_4eC39HqLyjWDarjtT1zdp7dc' }
  let(:stripe_invoice_metadata) { { key: 'value' } }
  let(:stripe_invoice) { Stripe::Invoice.new(id: stripe_invoice_id) }

  subject do
    described_class.new(stripe_invoice_id:, stripe_invoice_metadata:, stripe_account_api_key:)
  end

  before do
    allow(::Stripe::Invoice).to receive(:update).and_return(stripe_invoice)
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.stripe_invoice_id).to eq(stripe_invoice_id)
      expect(subject.stripe_account_api_key).to eq(stripe_account_api_key)
      expect(subject.stripe_invoice_metadata).to eq(stripe_invoice_metadata)
    end
  end

  describe '#call' do
    it 'updates the stripe invoice with the correct parameters' do
      expect(::Stripe::Invoice).to receive(:update).with(
        stripe_invoice_id,
        {
          auto_advance: true,
          collection_method: 'send_invoice',
          metadata: stripe_invoice_metadata,
          days_until_due: 30
        },
        { api_key: stripe_account_api_key }
      ).and_return(stripe_invoice)

      subject.call
    end
  end

  describe '#invoice_update_params' do
    it 'returns the correct invoice update parameters' do
      params = subject.send(:invoice_update_params)
      expect(params).to include(
        auto_advance: true,
        collection_method: 'send_invoice',
        metadata: stripe_invoice_metadata,
        days_until_due: 30
      )
    end
  end
end
