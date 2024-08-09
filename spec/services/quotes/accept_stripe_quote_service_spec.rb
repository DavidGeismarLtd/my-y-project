# spec/services/quotes/accept_stripe_quote_service_spec.rb

require 'rails_helper'

RSpec.describe Quotes::AcceptStripeQuoteService, type: :service do
  let(:account) { create(:account, :with_global_config) }
  let(:user) { create(:user, :customer, account:) }
  let(:quote) { create(:quote, account:, stripe_quote_id: 'stripe_quote_id', billable: user, user:) }
  let(:stripe_account_api_key) { 'sk_test_4eC39HqLyjWDarjtT1zdp7dc' }
  let(:stripe_quote) { Stripe::Quote.new(id: 'stripe_quote_id') }

  subject { described_class.new(quote:, stripe_account_api_key:) }

  before do
    allow(::Stripe::Quote).to receive(:accept).and_return(stripe_quote)
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.quote).to eq(quote)
      expect(subject.stripe_account_api_key).to eq(stripe_account_api_key)
    end
  end

  describe '#call' do
    it 'accepts the stripe quote and updates the quote' do
      expect(quote).to receive(:update!).with(stripe_data: stripe_quote, status: :accepted).and_call_original
      expect(::Stripe::Quote).to receive(:accept).with(quote.stripe_quote_id, {},
                                                       { api_key: stripe_account_api_key }).and_return(stripe_quote)

      subject.call

      quote.reload
      expect(quote.stripe_data).to eq({ 'id' => 'stripe_quote_id' })
      expect(quote.status).to eq('accepted')
    end

    it 'wraps the operation in a transaction' do
      expect(ActiveRecord::Base).to receive(:transaction).and_call_original

      subject.call
    end
  end
end
