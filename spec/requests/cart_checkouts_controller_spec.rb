require 'rails_helper'
require_relative 'shared_context'

RSpec.describe CartCheckoutsController, type: :request do
  include_context 'requests_context'

  context 'when no current_user', wip: true do
    it 'redirects to sign up page' do
      get 'http://subdomain.lvh.me:3000/en/cart-checkout'
      expect(response).to redirect_to('/en/sign_up?checkout_type=cart')
    end
  end

  context 'with a current_user' do
    let(:user) { create(:user, account:) }
    before do
      sign_in user
      allow_any_instance_of(ActionDispatch::Request).to receive(:session) { OpenStruct.new(cart_1: [], enabled?: true) }
    end

    context 'with no stripe error' do
      it 'redirects to stripe checkout page' do
        allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_return(OpenStruct.new(url: '/stripe'))
        post 'http://subdomain.lvh.me:3000/fr/cart-checkout', params: { cart: { cart_items_attributes: [] } }
        expect(response).to redirect_to('/stripe')
      end
    end
    context 'with a stripe error' do
      it 'redirects back to cart' do
        allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_raise(Stripe::InvalidRequestError.new(
                                                                                       'random_message', 'random_param'
                                                                                     ))

        post 'http://subdomain.lvh.me:3000/fr/cart-checkout', params: { cart: { cart_items_attributes: [] } }
        expect(response).to redirect_to('/fr/cart')
      end
    end
  end
end
