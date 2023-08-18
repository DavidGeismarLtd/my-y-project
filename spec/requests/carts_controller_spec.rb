require 'rails_helper'
require_relative 'shared_context'

RSpec.describe CartsController, type: :request do
  include_context 'requests_context'

  # describe 'POST #add' do
  #   let(:product) { create(:product, account:) }
  #   let(:checkout_params) { { product_id: product.id } }

  #   before do
  #     set_session("tenant_#{account.id}_currency" => 'EUR')
  #     allow_any_instance_of(CartsController).to receive(:learning_item_has_available_seats).and_return(true)
  #     allow_any_instance_of(CartsController).to receive(:cart_includes_product).and_return(false)
  #   end

  #   # it 'authorizes the cart addition' do
  #   #   expect(controller).to authorize(:cart, :add?)
  #   #   post "/add_to_cart", params: { checkout: checkout_params }
  #   # end

  #   context 'when learning item has available seats' do
  #     it 'adds item to the session cart' do
  #       expect(controller).to receive(:add_item_to_session)
  #       post '/add_to_cart', params: { checkout: checkout_params }
  #     end

  #     it 'sets a success flash message' do
  #       post '/add_to_cart', params: { checkout: checkout_params }
  #       expect(flash[:success]).to be_present
  #     end
  #   end

  #   context 'when learning item does not have available seats' do
  #     before do
  #       allow(controller).to receive(:learning_item_has_available_seats).and_return(false)
  #     end

  #     it 'sets an error flash message' do
  #       post '/add_to_cart', params: { checkout: checkout_params }
  #       expect(flash[:error]).to be_present
  #     end
  #   end

  #   context 'when cart already includes the item' do
  #     before do
  #       allow(controller).to receive(:cart_includes_product).and_return(true)
  #     end

  #     it 'sets an error flash message' do
  #       post '/add_to_cart', params: { checkout: checkout_params }
  #       expect(flash[:error]).to be_present
  #     end
  #   end

  #   it 'redirects back' do
  #     post '/add_to_cart', params: { checkout: checkout_params }
  #     expect(response).to redirect_to(root_path)
  #   end
  # end

  # describe 'PATCH #reset' do
  #   let(:cart_params) { { cart_items_attributes: [{ product_id: 1, quantity: 2 }] } }
  #   let(:session_cart) { [{ product_id: 1, quantity: 2 }] }

  #   before do
  #     allow(controller).to receive(:cart_params).and_return(cart_params)
  #     allow(controller).to receive(:session).and_return({ "cart_#{account.id}" => session_cart })
  #   end

  #   it 'resets the cart in the session' do
  #     expect(controller).to receive(:render).with(json: session_cart)
  #     post '/reset-cart', params: cart_params
  #     expect(session["cart_#{account.id}"]).to eq(cart_params[:cart_items_attributes])
  #   end
  # end

  # describe 'PATCH #update' do
  #   let(:cart_params) { { cart_items_attributes: [{ product_id: 1, quantity: 2 }] } }
  #   let(:session_cart) { [{ product_id: 1, quantity: 2 }] }

  #   before do
  #     allow(controller).to receive(:cart_params).and_return(cart_params)
  #     allow(controller).to receive(:session).and_return({ "cart_#{account.id}" => session_cart })
  #   end

  #   it 'updates the cart in the session' do
  #     expect(controller).to receive(:render).with(nothing: true)
  #     patch '/cart', params: cart_params
  #     expect(session["cart_#{account.id}"]).to eq(cart_params[:cart_items_attributes])
  #   end
  # end

  # describe 'post #remove' do
  #   let(:product) { create(:product, account:) }
  #   let(:session_cart) { [{ 'product_id' => product.id }] }

  #   before do
  #     allow(controller).to receive(:session).and_return({ "cart_#{account.id}" => session_cart })
  #   end

  #   it 'removes the item from the session cart' do
  #     expect(controller).to receive(:render).with(nothing: true)
  #     post '/remove_from_cart', params: { product_id: product.id }
  #     expect(session["cart_#{account.id}"]).to be_empty
  #   end

  #   it 'sets a success flash message' do
  #     post '/remove_from_cart', params: { product_id: product.id }
  #     expect(flash[:success]).to be_present
  #   end

  #   it 'redirects to the cart page' do
  #     post '/remove_from_cart', params: { product_id: product.id }
  #     expect(response).to redirect_to(cart_path)
  #   end
  # end

  # describe 'GET #show' do
  #   let(:session_cart) { [{ product_id: 1, quantity: 2 }] }

  #   before do
  #     allow(controller).to receive(:session_cart_params).and_return({ cart_items_attributes: session_cart })
  #   end

  #   it 'assigns a new cart' do
  #     expect(Cart).to receive(:new).with(session_cart)
  #     get '/cart'
  #   end

  #   it 'renders the show template' do
  #     get '/fr/cart'
  #     expect(response).to render_template(:show)
  #   end
  # end
end
