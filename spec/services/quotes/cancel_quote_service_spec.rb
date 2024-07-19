# spec/services/quotes/stripe/cancel_quote_service_spec.rb

require 'rails_helper'

RSpec.describe Quotes::Stripe::CancelQuoteService, type: :service do
  let(:account) { create(:account, :with_global_config) }
  let(:user) { create(:user, :customer, account:) }
  let(:quote) { create(:quote, account:, stripe_quote_id: 'stripe_quote_id', user:, billable: user) }
  let(:stripe_account_api_key) { 'sk_test_4eC39HqLyjWDarjtT1zdp7dc' }
  let(:stripe_quote) { Stripe::Quote.construct_from(id: 'stripe_quote_id', status: 'canceled') }

  subject { described_class.new(quote:, stripe_account_api_key:) }

  before do
    allow(::Stripe::Quote).to receive(:cancel).and_return(stripe_quote)
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.quote).to eq(quote)
      expect(subject.stripe_account_api_key).to eq(stripe_account_api_key)
    end
  end

  describe '#call' do
    it 'cancels the stripe quote and updates the quote' do
      expect(::Stripe::Quote).to receive(:cancel).with(quote.stripe_quote_id, {},
                                                       { api_key: stripe_account_api_key }).and_return(stripe_quote)
      expect(quote).to receive(:update!).with(stripe_data: stripe_quote, status: stripe_quote.status).and_call_original

      result = subject.call

      expect(result).to eq(stripe_quote)
      quote.reload
      expect(quote.stripe_data).to eq({ 'id' => 'stripe_quote_id', 'status' => 'canceled' })
      expect(quote.status).to eq('canceled')
    end

    it 'wraps the operation in a transaction' do
      expect(ActiveRecord::Base).to receive(:transaction).and_call_original

      subject.call
    end

    context 'when an error occurs' do
      before do
        allow(::Stripe::Quote).to receive(:cancel).and_raise(Stripe::StripeError.new('Some error'))
      end

      it 'raises the error and does not update the quote' do
        expect(quote).not_to receive(:update!)

        expect { subject.call }.to raise_error(Stripe::StripeError)
      end
    end
  end
end
