require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'QuotesController', type: :request do
  include_context 'requests_context'
  let(:user) { create(:user, account:) }
  describe 'GET #new' do
    context 'when user is not logged in' do
      it 'redirects to identify user path' do
        get new_quote_path(I18n.locale)
        expect(response).to redirect_to(identify_user_path)
      end
    end

    context 'when user is logged in' do
      before { sign_in user }

      it 'renders the new template' do
        get new_quote_path(I18n.locale)
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'POST #create' do
    context 'when user is logged in' do
      before { sign_in user }

      context 'with valid parameters' do
        it 'creates a new quote and redirects' do
          allow(Stripe::CreateQuoteService).to receive(:call).with(anything).and_return(nil)
          expect do
            post quotes_path(I18n.locale), params: { quote: FactoryBot.attributes_for(:quote) }
          end.to change(Quote, :count).by(1)
          expect(response).to redirect_to(profile_path)
        end
      end

      context 'with invalid parameters' do
        it 'does not create a quote and renders new' do
          expect do
            post quotes_path(I18n.locale), params: { quote: {} }
          end.to_not change(Quote, :count)
          expect(response).to render_template(:new)
        end
      end
    end
  end

  describe 'PATCH #accept_quote' do
    let(:user) { create(:user, account:) }
    let(:quote) { create(:quote, account:, user:) }
    before do
      allow(Quotes::AcceptQuoteAndHandleInvoiceService).to receive(:call).and_return(nil)
      sign_in user
    end
    context 'when quote is valid' do
      it 'accepts the quote and redirects' do
        patch "/accept-quote/#{quote.id}"
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include('Quote accepted successfully')
      end
    end

    context 'when there is a Stripe error' do
      before do
        allow(Quotes::AcceptQuoteAndHandleInvoiceService)
          .to receive(:call)
          .and_raise(Stripe::StripeError.new('Stripe error'))
      end

      it 'handles the Stripe error and redirects' do
        patch "/accept-quote/#{quote.id}"
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include('There was a problem processing your request. Please try again later.')
      end
    end
  end
end
