require 'rails_helper'

RSpec.describe DirectCheckoutsController, type: :request do
  before { ActsAsTenant.current_tenant = account }
  # I18n.locale = :fr

  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_app_style,
      :with_en_language,
      :with_fr_language,
      :with_shop,
      subdomain: 'app'
    )
  end
  let(:author) do
    create(:author, account: account)
  end

  let(:program) do
    create(:program, account: account, author: author)
  end

  let(:learning_item) do
    create(
      :session,
      :with_future_start_date_and_end_date,
      program: program,
      account: account
    )
  end

  let(:checkout_params) do
    {
      product_id: product.id,
      learning_item_global_id: learning_item.to_global_id.to_s
    }
  end

  let!(:product) do
    create(
      :product,
      learning_item: program,
      account: account,
      stripe_checkout_mode: stripe_checkout_mode
    )
  end

  let(:stripe_checkout_mode) { 'payment' }
  let(:session_has_available_seats) { true }
  before do
    create_page('all', account)
    allow(SessionHasAvailableSeatsService).to receive(:call).and_return(session_has_available_seats)
  end

  let(:direct_checkout_url) { direct_checkouts_url(I18n.locale, subdomain: 'app', domain: 'lvh.me', port: 3000) }

  context 'when current step is sign up' do
    before do
      allow_any_instance_of(CheckoutService).to receive(:current_step).and_return(:sign_up)
      post(
        direct_checkout_url,
        params: {
          checkout: checkout_params
        },
        headers: {
          'HTTP_REFERER' => 'stackoverflow.com'
        }
      )
    end
    it 'redirects to sign up page' do
      expect(response).to redirect_to(
        new_user_registration_path(
          checkout_type: 'direct',
          checkout: checkout_params
        )
      )
    end
    it 'stores the user location in the session' do
      pending
      expect(session['user_return_to']).to eq(
        product_path(
          product,
          checkout_params
        )
      )
    end
  end
  context 'when checkout step is ready to checkout' do
    before :each, stripe_api_error: true do
      allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_raise(Stripe::APIError)
    end

    before :each, stripe_invalid_request_error: true do
      allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_raise(
        Stripe::InvalidRequestError.new('my invalid stripe message', 'my invalid param')
      )
    end

    before :each, stripe_success: true do
      allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_return(OpenStruct.new(url: '/stripe'))
    end

    before :each, learning_api_error: true do
      allow(SessionHasAvailableSeatsService).to receive(:call).and_raise(
        Learning360::ApiResponseError
      )
    end

    before do
      allow_any_instance_of(DirectCheckoutsController).to receive(:subscribe_user_to_free_product).and_return(nil)
      allow_any_instance_of(CheckoutService).to receive(:current_step).and_return(:ready_to_checkout)
      post direct_checkout_url, params: {
        checkout: checkout_params
      }
    end
    context 'with a Learning360::ApiResponseError', learning_api_error: true do
      it 'redirects to the current product' do
        expect(response).to redirect_to(product_path(I18n.locale, product))
      end

      it 'shows an error message' do
        follow_redirect!
        expect(response.body).to include('An error happened')
      end
    end

    context 'with a full session' do
      let(:session_has_available_seats) { false }
      it 'redirects to the current product with error message' do
        expect(response).to redirect_to(product_path(I18n.locale, product))
      end

      it 'shows an error message' do
        follow_redirect!
        full_session_error_message = I18n.t('checkout.errors.full_session', session_details: learning_item.yunoo_title)
        expect(response.body).to include(full_session_error_message)
      end
    end

    context 'with a free product' do
      let(:stripe_checkout_mode) { 'free' }
      it 'redirects to the thank you page' do
        expect(response).to redirect_to(thank_you_path(free_product_id: product.id))
      end
    end

    context 'with a paid product' do
      context 'with a successfull stripe session', stripe_success: true do
        it 'redirects to stripe checkout page' do
          expect(response).to redirect_to('/stripe')
        end
        it 'updates the session with checkout params' do
          expect(session["direct_buy_#{account.id}"]).to eq([{
                                                              product_id: product.id.to_s,
                                                              learning_item_global_id: learning_item.to_global_id.to_s
                                                            }])
        end
      end

      context 'with a stripe error' do
        context 'with a Stripe::APIError', stripe_api_error: true do
          it 'redirects to product path with an error message' do
            expect(response).to redirect_to(product_path(I18n.locale, product))
          end

          it 'displays error message' do
            follow_redirect!
            expect(response.body).to include(I18n.t('checkout.errors.stripe.api_error'))
          end
        end

        context 'with a Stripe::InvalidRequestError', stripe_invalid_request_error: true do
          it 'redirects to the product path with an error message' do
            expect(response).to redirect_to(product_path(I18n.locale, product))
          end
          it 'displays error message' do
            follow_redirect!
            expect(response.body).to include(
              'my invalid stripe message'
            )
          end
        end
      end
    end
  end
end
