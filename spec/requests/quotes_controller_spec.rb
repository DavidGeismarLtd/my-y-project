# spec/requests/quotes_spec.rb

require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'Quotes', type: :request do
  include_context 'requests_context'

  let(:user) { create(:user, :customer, account:) }
  let(:product) { create(:product, account:) }
  let(:quote_params) do
    {
      billable_kind: 'individual',
      to_country: 'US',
      to_first_name: 'John',
      to_last_name: 'Doe',
      to_email: 'john.doe@example.com',
      to_phone: '123-456-7890',
      to_line_1: '123 Main St',
      to_line_2: 'Apt 4',
      to_city: 'Anytown',
      to_postal_code: '12345',
      to_company_name: 'Company Inc.',
      to_tax_number: 'TAX123',
      to_contact_first_name: 'John',
      to_contact_last_name: 'Doe',
      to_contact_email: 'john.doe@example.com',
      to_contact_phone: '123-456-7890',
      product_id: product.id,
      line_items_attributes: [
        { product_id: product.id, quantity: 2 }
      ]
    }
  end

  before do
    sign_in user
  end

  describe 'GET /new' do
    it 'renders the new template with a new quote and billing detail' do
      get new_quote_path(locale: :fr, product_id: product.id)
      expect(response).to have_http_status(:ok)
    end

    it 'authorizes the quote' do
      expect_any_instance_of(QuotesController).to receive(:authorize).with(instance_of(Quote))
      get new_quote_path(locale: :fr, product_id: product.id)
    end
  end

  describe 'POST /create' do
    context 'with valid params' do
      it 'creates a new Quote' do
        expect do
          post quotes_path, params: { quote: quote_params, locale: :fr}
        end.to change(Quote, :count).by(1)
      end

      it 'redirects to the created quote' do
        post quotes_path, params: { quote: quote_params, locale: :fr }
        expect(response).to redirect_to(quote_path(Quote.last))
      end

      it 'enqueues the CreateQuoteJob' do
        expect(Stripe::CreateQuoteJob).to receive(:perform_later).with(instance_of(Integer))
        post quotes_path, params: { quote: quote_params, locale: :fr }
      end
    end

    context 'with invalid params' do
      before do
        allow_any_instance_of(Quote).to receive(:save).and_return(false)
      end

      it 'does not create a new Quote' do
        expect do
          post quotes_path, params: { quote: quote_params, locale: :fr }
        end.not_to change(Quote, :count)
      end

      it 're-renders the new template with billing detail' do
        post quotes_path, params: { quote: quote_params, locale: :fr }
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'GET /show' do
    let(:quote) { create(:quote, account:, billable: user, user:) }

    it 'renders the show template with the requested quote' do
      get quote_path(quote, locale: :fr)
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'POST /accept_quote' do
    let!(:quote) { create(:quote, :with_invoice, account:, billable: user, user:) }

    before do
      allow(Quotes::AcceptQuoteAndHandleInvoiceService).to receive(:call).and_return(true)
    end

    it 'calls the AcceptQuoteAndHandleInvoiceService and redirects to the invoice path' do
      expect(Quotes::AcceptQuoteAndHandleInvoiceService).to receive(:call).with(quote:,
                                                                                stripe_account_api_key: instance_of(String))
      patch accept_quote_path(quote, locale: :fr)
      quote.reload
      expect(response).to redirect_to(invoice_path(:fr, quote.invoice))
      # expect(flash[:success]).to eq(I18n.t('flash.quotes.accept.success')) not sure why
    end

    it 'rescues from Stripe::StripeError and redirects to the quote path with an error message' do
      allow(Quotes::AcceptQuoteAndHandleInvoiceService).to receive(:call).and_raise(Stripe::StripeError.new('Some error'))
      expect(Sentry).to receive(:capture_exception).with(instance_of(Stripe::StripeError))
      patch accept_quote_path(quote, locale: :fr)
      expect(response).to redirect_to(quote_path(quote))
      expect(flash[:error]).to eq('There was a problem processing your request. Please try again later.')
    end
  end

  describe 'POST /cancel_quote' do
    let!(:quote) { create(:quote, account:, billable: user, user:) }
    before do
      allow(Quotes::Stripe::CancelQuoteService).to receive(:call).and_return(true)
    end

    it 'calls the CancelQuoteService and redirects to the quote path' do
      expect(Quotes::Stripe::CancelQuoteService).to receive(:call).with(quote:,
                                                                        stripe_account_api_key: instance_of(String))
      patch cancel_quote_path(quote, locale: :fr)
      expect(response).to redirect_to(quote_path(quote))
      # expect(flash[:success]).to eq(I18n.t('flash.quotes.cancel.success')) not sure why
    end
  end
end
