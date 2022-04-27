require 'rails_helper'

RSpec.describe 'Direct Buy a product', type: :feature, js: true do
  before { ActsAsTenant.current_tenant = account }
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
      stripe_price_id: stripe_price_id,
      stripe_product_id: stripe_product_id,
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
  context 'subscription product' do
    let(:stripe_price_id) { 'price_1KdLASKKjaxwtHS6hGCUuyDY' }
    let(:stripe_product_id) { 'prod_LJz8wLxY9hwM5N' }
    let(:stripe_checkout_mode) { 'subscription' }
    context 'when learning item is a program' do
      let(:learning_item) { create(:program, :with_future_start_date_sessions, account: account) }
      context 'When a signed in user is buying a product' do
        before do
          sign_in customer
          visit product_path(subdomain: 'test-product', id: product.id)
          find('#buy-cta-desktop').click
        end

        it 'ends up on the stripe checkout page for the subscription product' do
          expect(current_url).to match('checkout')
          expect(page).to have_content('99,50 €')
          expect(page).to have_content('Facturé toutes les semaines')
          expect(page).to have_content('Marketing: Get started with digital marketing')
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

        it 'ends up on the stripe checkout page for the subscription product' do
          expect(current_url).to match('checkout')
          expect(page).to have_content('99,50 €')
          expect(page).to have_content('Facturé toutes les semaines')
          expect(page).to have_content('Marketing: Get started with digital marketing')
        end
      end
    end
  end
end
