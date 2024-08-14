require 'rails_helper'

RSpec.describe Stripe::CreateQuoteService do
  # Assuming account has a demo_status attribute
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
  end
  let(:user) { create(:user, account:) }
  let(:author) { create(:author, account:) }
  let(:product) { create(:product, account:, author:) }
  # let(:line_item) { create(:line_item, product: product, quantity: 1, account:, line_itemable: quote) }
  let(:quote) { create(:quote, user:, account:, billable: user) }
  let(:service) { described_class.new(quote:) }

  let(:mocked_stripe_quote) do
    double('Stripe::Quote', id: 'sq_123', status: 'draft', number: 'Q-001', expires_at: Time.zone.now + 7.days,
                            amount_total: 10_000, total_details: OpenStruct.new(amount_discount: 1000, amount_tax: 500), amount_subtotal: 9000, pdf: mocked_tempfile)
  end
  let(:mocked_finalized_stripe_quote) do
    double('Stripe::Quote', id: 'sq_123', status: 'open', pdf: mocked_tempfile)
  end
  let(:mocked_tempfile) do
    double('Tempfile', write: true, rewind: true, close: true, unlink: true, binmode: true, attached: true)
  end

  before do
    allow(service).to receive(:stripe_mode).and_return('test')
    allow(service).to receive(:attach_pdf_to_quote).and_return(true)
    allow(service).to receive(:broadcast_quote).and_return(true)
    allow(user).to receive('stripe_test_customer_id').and_return('cus_123')
    allow(Stripe::Customer).to receive(:update).and_return(double(id: 'cus_123'))
    allow(Stripe::Quote).to receive(:retrieve).and_return(mocked_stripe_quote)
    allow(Stripe::Quote).to receive(:create).and_return(mocked_stripe_quote)
    allow(Stripe::Quote).to receive(:finalize_quote).and_return(mocked_finalized_stripe_quote)
    allow(Tempfile).to receive(:new).and_return(mocked_tempfile)
    allow(quote).to receive(:pdf_record).and_return(double(attached?: true))
    allow(QuoteMailer).to receive_message_chain(:with, :send_quote, :deliver_now)
  end

  describe '#initialize' do
    it 'initializes with a quote and sets the account' do
      expect(service.quote).to eq(quote)
      expect(service.account).to eq(account)
    end
  end
  describe '#call' do
    context 'when successful' do
      before { service.call }

      it 'creates a stripe quote' do
        expect(Stripe::Quote).to have_received(:create).with(any_args) # Adjust arguments as needed
      end

      it 'finalizes the stripe quote' do
        expect(Stripe::Quote).to have_received(:finalize_quote).with(mocked_stripe_quote.id, {},
                                                                     { api_key: an_instance_of(String) })
      end

      it 'updates the quote with stripe data' do
        expect(quote.stripe_quote_id).to eq(mocked_stripe_quote.id)
        expect(quote.status).to eq(mocked_finalized_stripe_quote.status)
        # Check other updated attributes
      end

      it 'sends the quote to the customer' do
        expect(QuoteMailer).to have_received(:with).with(quote:)
      end
    end
  end

  describe '#stripe_account_api_key' do
    context 'when the account is in demo mode' do
      before { allow(account).to receive(:demo?).and_return(true) }

      it 'returns the test stripe account api key' do
        expect(service.send(:stripe_account_api_key)).to eq(account.global_config.test_stripe_account_api_key)
      end
    end

    context 'when the account is not in demo mode' do
      before { allow(account).to receive(:demo?).and_return(false) }

      it 'returns the live stripe account api key' do
        expect(service.send(:stripe_account_api_key)).to eq(account.global_config.live_stripe_account_api_key)
      end
    end
  end
end
