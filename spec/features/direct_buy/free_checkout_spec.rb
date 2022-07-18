require 'rails_helper'

RSpec.describe 'Direct Buy a free product', type: :feature, js: true do
  before { ActsAsTenant.current_tenant = account }
  let(:stripe_checkout_mode) { 'free' }
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-product'
    )
  end

  let!(:product_page) do
    create(
      :page,
      account: account,
      name: 'product'
    )
  end

  let!(:app_style) do
    create(
      :app_style,
      account: account
    )
  end
  let(:customer) do
    create(:user, :customer, account: account)
  end
  let(:product) do
    create(
      :product,
      :published,
      stripe_checkout_mode: stripe_checkout_mode,
      learning_item: learning_item,
      account: account
    )
  end

  before do
    create_page('all', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-product.lvh.me'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end
  context 'when learning item is a program' do
    let(:learning_item) { create(:program, :with_future_start_date_sessions, account: account) }
    context 'when session has available seats' do
      context 'When a signed in subscribing ot a free product' do
        before do
          allow_any_instance_of(
            DirectCheckoutsController
          ).to receive(:session_checkout_has_available_seats)
            .and_return(true)

          sign_in customer
          visit product_path(subdomain: 'test-product', id: product.id)
          find('#buy-cta-desktop').click
        end

        it 'ends up on the stripe checkout page for the one time payment product' do
          expect(current_path).to match("thank-you?free_product_id=#{product.id}")
        end
      end
    end
    context 'when session is fully booked' do
      before do
        allow_any_instance_of(
          DirectCheckoutsController
        ).to receive(:session_checkout_has_available_seats)
          .and_return(false)

        sign_in customer
        visit product_path(subdomain: 'test-product', id: product.id)
        find('#buy-cta-desktop').click

        it 'redirects to the product page' do
          expect(current_path).to match(product_path(product))
        end

        it 'shows an error message' do
          expect(page).to have_content(
            I18n.t(
              'checkout.errors.full_session',
              session_details: current_learning_item.yunoo_title
            )
          )
        end
      end
    end
  end
  context 'when learning item is a group' do
    let(:learning_item) { create(:group, account: account) }
    context 'When a signed in user is buying a product' do
      before do
        sign_in customer
        visit product_path(subdomain: 'test-product', id: product.id)
        find('#buy-cta-desktop').click
      end

      it 'redirect to the thank you page' do
        expect(current_path).to match("thank-you?free_product_id=#{product.id}")
      end
    end
  end
end
