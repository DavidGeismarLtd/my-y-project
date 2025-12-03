require 'rails_helper'
require_relative 'shared_context'

RSpec.describe DirectCheckoutsController, type: :request do
  include_context 'requests_context'

  let(:author) do
    create(:author, account:)
  end

  let(:program) do
    create(:three_sixty_learning_program, account:, author:)
  end

  let(:learning_item) do
    create(
      :three_sixty_learning_session,
      :with_future_start_date_and_end_date,
      program:,
      account:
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
      :published,
      sessions_selection_mode: 'automatic_next_earliest_future_start_date',
      learning_item: program,
      account:,
      acquisition_mode:
    )
  end

  let(:acquisition_mode) { 'payment' }
  let(:session_has_available_seats) { true }
  before do
    allow(SessionHasAvailableSeatsService).to receive(:call).and_return(session_has_available_seats)
  end

  let(:direct_checkout_url) { direct_checkouts_url(I18n.locale, subdomain: 'subdomain', domain: 'lvh.me', port: 3000) }
  let(:current_user) { build_stubbed(:user, account:) }
  # context 'when current step is sign up' do
  #   before do
  #     allow_any_instance_of(CheckoutService).to receive(:current_step).and_return(:sign_up)
  #     post(
  #       direct_checkout_url,
  #       params: {
  #         checkout: checkout_params
  #       },
  #       headers: {
  #         'HTTP_REFERER' => 'stackoverflow.com'
  #       }
  #     )
  #   end
  #   it 'redirects to sign up page' do
  #     expect(response).to redirect_to(
  #       new_user_registration_path(
  #         checkout_mode: 'payment',
  #         checkout_type: 'direct'
  #       )
  #     )
  #   end
  #   it 'stores the user location in the session' do
  #     expect(session['user_return_to']).to eq(
  #       direct_checkouts_path(I18n.locale, checkout: { learning_item_global_id: learning_item.to_global_id.to_s, product_id: product.id})
  #     )
  #   end
  # end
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
      allow_any_instance_of(DirectCheckoutsController).to receive(:current_user).and_return(current_user)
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
        full_session_error_message = I18n.t('checkout.errors.full_session', session_details: learning_item.lms_name)
        expect(response.body).to include(full_session_error_message)
      end
    end

    context 'with a free product' do
      let(:acquisition_mode) { 'free' }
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
