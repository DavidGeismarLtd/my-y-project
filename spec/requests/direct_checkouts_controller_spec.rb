require 'rails_helper'

RSpec.describe DirectCheckoutsController, type: :request do
  before { ActsAsTenant.current_tenant = account }

  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_app_style,
      :with_shop,
      subdomain: 'app'
    )
  end

  before do
    I18n.locale = :en
    create_page('all', account)
  end

  context 'when no current_user', wip: true do
    it 'redirects to sign up page' do
      get 'http://app.lvh.me:3000/en/direct-checkout'
      expect(response).to redirect_to('/en/sign_up')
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
        get 'http://app.lvh.me:3000/en/direct-checkout'
        expect(response).to redirect_to('/stripe')
      end
    end
    # context 'with a stripe error' do
    #   it 'redirects back to cart' do
    #     allow_any_instance_of(CheckoutService).to receive(:stripe_session).and_raise(Stripe::InvalidRequestError.new(
    #                                                                                    'random_message', 'random_param'
    #                                                                                  ))
    #     get 'http://app.lvh.me:3000/en/direct-checkout'
    #     expect(response).to redirect_to('/en/cart')
    #   end
    # end
  end
end
