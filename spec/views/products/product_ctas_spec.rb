# spec/views/product_spec.rb

require 'rails_helper'

RSpec.describe 'products/_product_ctas.html.erb', type: :view do
  let(:account) { create(:account, :with_global_config, :with_default_language_fr, :with_default_currency_eur) }
  let(:learning_item) { create(:three_sixty_learning_group, account:) }
  let(:product) { create(:product, account:, learning_item:) }
  let(:user) { create(:user, account:) }
  let(:currency) { create(:currency) }
  before do
    allow(view).to receive(:current_currency).and_return(currency)
    allow(view).to receive(:current_tenant).and_return(account)
  end
  context 'when there is a current_user' do
    before do
      allow(view).to receive(:current_user).and_return(user)
    end
    context 'when product is registrable' do
      before do
        allow(product).to receive(:registrable?).and_return(true)
      end
      context 'when user is an organization owner' do
        before do
          user.type = 'OrganizationOwner'
          render partial: 'products/product_ctas', locals: { product:, cart_has_product: false }
        end

        it 'renders the organization owner CTA' do
          expect(rendered).to have_css('.btn-secondary', text: I18n.t('views.products.show.train_collaborators'))
        end
      end

      context 'when user has access to product' do
        before do
          allow(user).to receive(:has_access_to_product?).with(product).and_return(true)
          render partial: 'products/product_ctas', locals: { product:, cart_has_product: false }
        end

        it 'renders the access to product CTA' do
          expect(rendered).to have_css('.btn-primary', text: I18n.t('views.products.show.access_course.cta_text'))
        end
      end

      context 'when product should display sessions selector' do
        before do
          allow(product).to receive(:should_display_sessions_selector?).and_return(true)
          render partial: 'products/product_ctas', locals: { product:, cart_has_product: false }
        end

        it 'renders the sessions selector CTA' do
          expect(rendered).to have_css('.btn-primary', text: I18n.t('views.programs.show.session_selectable_cta'))
        end
      end

      context 'when product is free' do
        before do
          product.acquisition_mode = 'free'
          render partial: 'products/product_ctas', locals: { product:, cart_has_product: false }
        end

        it 'renders the free subscribe CTA' do
          expect(rendered).to have_css('.btn-primary', text: I18n.t('views.products.show.free_subscribe_cta'))
        end
      end

      context 'when product is subscription' do
        before do
          product.acquisition_mode = 'subscription'
          render partial: 'products/product_ctas', locals: { product:, cart_has_product: false }
        end

        it 'renders the subscription CTA' do
          expect(rendered).to have_css('.btn-primary', text: I18n.t('views.products.show.subscribe_cta'))
        end
      end

      context 'when product is in cart' do
        before do
          render partial: 'products/product_ctas', locals: { product:, cart_has_product: true }
        end

        it 'renders the access cart CTA' do
          expect(rendered).to have_css('.btn-tertiary', text: I18n.t('ctas.cart.access'))
        end
      end

      context 'when product is not in cart' do
        before do
          render partial: 'products/product_ctas', locals: { product:, cart_has_product: false }
        end

        it 'renders the add to cart CTA' do
          expect(rendered).to have_css('.btn-secondary', text: I18n.t('ctas.cart.add'))
        end

        it 'renders the buy now CTA' do
          expect(rendered).to have_css('.btn-primary', text: I18n.t('views.products.show.buy_now_cta'))
        end
      end
    end
  end
end
