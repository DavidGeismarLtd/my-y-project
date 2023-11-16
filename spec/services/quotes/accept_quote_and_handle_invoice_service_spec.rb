require 'rails_helper'

RSpec.describe Quotes::AcceptQuoteAndHandleInvoiceService, type: :service do
  describe '#call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:user) { create(:user, :customer, account:) }
    let(:quote) { create(:quote, account:, user:) } # Adjust this to match your factory setup
    let(:stripe_account_api_key) { 'your_stripe_api_key' }
    let(:service) { described_class.new(quote:, stripe_account_api_key:) }

    before do
      # Mock Stripe API responses
      allow(Stripe::Quote).to receive(:accept).and_return(mocked_stripe_quote)
      allow(Stripe::Invoice).to receive(:update).and_return(mocked_stripe_invoice)
      allow(Stripe::Invoice).to receive(:finalize_invoice).and_return(mocked_stripe_invoice)
      allow(URI).to receive(:open).and_return(mocked_file_stream)
    end

    let(:mocked_stripe_quote) { double('Stripe::Quote', id: 'sq_123', metadata: {}.to_json, invoice: 'in_123') }
    let(:mocked_stripe_invoice) do
      double('Stripe::Invoice', id: 'in_123', status: 'open', total: 1000, subtotal: 800, tax: 200, discount: 0,
                                currency: 'usd', customer_email: 'customer@example.com', invoice_pdf: 'http://example.com/invoice.pdf')
    end
    let(:mocked_file_stream) { double('File', read: 'PDF content', close: true) }

    it 'accepts the quote and handles the invoice' do
      expect { service.call }.to change(Invoice, :count).by(1)

      invoice = Invoice.last

      expect(invoice.quote_id).to eq(quote.id)
      expect(invoice.status).to eq('open')
      expect(invoice.total_with_tax_cents).to eq(1000)
      # ... more assertions for other attributes ...

      # Test that the PDF is attached
      expect(invoice.pdf_record.attached?).to be true
    end

    it 'updates the quote status to accepted' do
      service.call
      expect(quote.reload.status).to eq('accepted')
    end

    context 'when there is an error with Stripe' do
      before do
        allow(Stripe::Quote).to receive(:accept).and_raise(Stripe::StripeError.new('Stripe error'))
      end

      it 'raises a Stripe error' do
        expect { service.call }.to raise_error(Stripe::StripeError)
      end
    end

    # Add more contexts/tests for different scenarios as needed
  end
end
