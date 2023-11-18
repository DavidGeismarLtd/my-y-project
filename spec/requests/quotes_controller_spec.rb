require 'rails_helper'

RSpec.describe 'QuotesController', type: :request do
  describe 'GET #new' do
    context 'when user is not logged in' do
      it 'redirects to identify user path' do
        get new_quote_path
        expect(response).to redirect_to(identify_user_path)
      end
    end

    context 'when user is logged in' do
      before { sign_in user }

      it 'renders the new template' do
        get new_quote_path
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'POST #create' do
    context 'when user is logged in' do
      before { sign_in user }

      context 'with valid parameters' do
        it 'creates a new quote and redirects' do
          expect do
            post quotes_path, params: { quote: FactoryBot.attributes_for(:quote) }
          end.to change(Quote, :count).by(1)
          expect(response).to redirect_to(profile_path)
        end
      end

      context 'with invalid parameters' do
        it 'does not create a quote and renders new' do
          expect do
            post quotes_path, params: { quote: invalid_attributes }
          end.to_not change(Quote, :count)
          expect(response).to render_template(:new)
        end
      end
    end
  end

  describe 'POST #accept_quote' do
    let(:account) { create(:account, :with_global_config) }
    let(:user) { create(:user, account:) }
    let(:quote) { create(:quote, account:, user:) }

    context 'when quote is valid' do
      it 'accepts the quote and redirects' do
        patch accept_quote_path(quote)
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include('Quote accepted successfully')
      end
    end

    context 'when there is a Stripe error' do
      before do
        allow_any_instance_of(Quotes::AcceptQuoteAndHandleInvoiceService)
          .to receive(:call)
          .and_raise(Stripe::StripeError.new('Stripe error'))
      end

      it 'handles the Stripe error and redirects' do
        patch accept_quote_path(quote)
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include('There was a problem processing your request. Please try again later.')
      end
    end
  end

  # ... similar specs for other actions ...

  def sign_in(user)
    # Implement this method based on your authentication logic
  end

  def identify_user_path
    # Implement this method or replace it with the actual path
  end

  def profile_path
    # Implement this method or replace it with the actual path
  end

  def invalid_attributes
    # Define invalid attributes for a quote
  end
end
