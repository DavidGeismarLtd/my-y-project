require 'rails_helper'

RSpec.describe CartCheckoutsController, type: :request do
  context 'when no current_user', wip: true do
    it 'redirects to sign up page' do
      get 'http://app.lvh.me:3000/en/cart-checkout'
      expect(response).to redirect_to('/en/sign_up?checkout_type=cart')
    end
  end

  context 'with a current_user' do
    let(:user) { create(:user) }
    before do
      sign_in user
      allow_any_instance_of(ActionDispatch::Request).to receive(:session) { { cart_1: [] } }
    end

    context 'with no stripe error' do
      it 'redirects to stripe checkout page' do
        allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_return(OpenStruct.new(url: '/stripe'))
        get 'http://app.lvh.me:3000/en/cart-checkout'
        expect(response).to redirect_to('/stripe')
      end
    end
    context 'with a stripe error' do
      it 'redirects back to cart' do
        allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_raise(Stripe::InvalidRequestError.new(
                                                                                       'random_message', 'random_param'
                                                                                     ))
        get 'http://app.lvh.me:3000/en/cart-checkout'
        expect(response).to redirect_to('/en/cart')
      end
    end
  end
end
