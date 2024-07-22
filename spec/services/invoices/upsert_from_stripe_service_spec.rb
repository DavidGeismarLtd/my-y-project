# spec/services/invoices/create_from_stripe_service_spec.rb
require 'rails_helper'

RSpec.describe Invoices::UpsertFromStripeService, type: :service, use_truncation: true do
  let(:account) { create(:account, :with_global_config, :with_default_language_fr, :with_default_currency_eur) }
  let(:stripe_invoice_id) { 'inv_123' }
  let!(:user) { create(:user, first_name: 'Ramon', account:, stripe_live_customer_id: 'cus_123') }
  let(:invoice) { create(:invoice, account:, user:, stripe_invoice_id:, billable: user) }
  let!(:originator) { create(:quote, account:, user:) }
  let!(:product) { create(:product, stripe_live_product_id: 'prod_123', account:) }
  let(:livemode) { true }
  let(:stripe_invoice) do
    OpenStruct.new(
      {
        'id' => stripe_invoice_id,
        'customer' => 'cus_123',
        'currency' => 'usd',
        'number' => '12345',
        'status' => 'paid',
        'subtotal_excluding_tax' => 1000,
        'total' => 1200,
        'tax' => 200,
        'total_discount_amounts' => [],
        'customer_email' => 'customer@example.com',
        'customer_name' => 'John Doe',
        'customer_address' => {
          'city' => 'San Francisco',
          'country' => 'US',
          'line1' => '123 Market St',
          'line2' => 'Suite 400',
          'postal_code' => '94103'
        },
        'lines' => {
          'data' => [
            {
              'price' => { 'product' => 'prod_123' },
              'description' => 'Product 1',
              'quantity' => 1,
              'amount_excluding_tax' => 1000,
              'currency' => 'usd'
            }
          ]
        },
        'invoice_pdf' => 'https://example.com/invoice.pdf'
      }
    )
  end
  let(:stripe_headers) { { account: originator.account, requested_mode: 'live' } }

  before do
    allow(Stripe::Invoice).to receive(:retrieve).with(stripe_invoice_id, stripe_headers).and_return(stripe_invoice)
    allow_any_instance_of(Invoices::UpsertFromStripeService).to receive(:stripe_headers).and_return(stripe_headers)
    allow(URI).to receive(:open).and_return(StringIO.new('PDF content'))
    allow_any_instance_of(Invoices::UpsertFromStripeService).to receive(:global_config).and_return(originator.account.global_config)
  end

  describe '#call' do
    subject(:service) do
      described_class.new(stripe_invoice_id:, originator:, livemode:)
    end

    it 'creates an invoice', :clean_db do
      expect { service.call }.to change(Invoice, :count).by(1)
    end

    it 'creates invoice items', :clean_db do
      expect { service.call }.to change(LineItem, :count).by(1)
    end

    context 'when the invoice already exists' do
      before { create(:invoice, account:, user:, stripe_invoice_id:, originator:) }

      it 'does not create a new invoice', :clean_db do
        expect { service.call }.not_to change(Invoice, :count)
      end

      it 'creates invoice items', :clean_db do
        expect { service.call }.to change(LineItem, :count).by(1)
      end
    end

    context 'when stripe invoice retrieval fails' do
      before do
        allow(Stripe::Invoice).to receive(:retrieve).and_raise(Stripe::InvalidRequestError.new('No such invoice',
                                                                                               'invoice'))
      end

      it 'raises an error', :clean_db do
        expect { service.call }.to raise_error(Stripe::InvalidRequestError)
      end
    end

    context 'when no billable object is found' do
      before do
        allow(User).to receive(:find_by).and_return(nil)
        allow(Organization).to receive(:find_by).and_return(nil)
      end

      it 'raises an ActiveRecord::RecordNotFound error', :clean_db do
        expect { service.call }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
