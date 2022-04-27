require 'rails_helper'
require 'spec_helper'

describe 'products/show.html.erb' do
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_active_premium_plan,
      :with_shop,
      subdomain: 'test-0'
    )
  end
  let(:author) do
    create(
      :author,
      account: account
    )
  end
  let(:program) do
    create(
      :program,
      :with_future_start_date_sessions,
      session_subscription_mode: session_subscription_mode || 'unique',
      author: author,
      account: account
    )
  end
  let(:product) do
    create(
      :product,
      stripe_checkout_mode: stripe_checkout_mode,
      price: '120',
      price_recurring_interval: 'month',
      learning_item: program,
      account: account
    )
  end
  before do
    ActsAsTenant.current_tenant = account
    assign(
      :ticket,
      Ticket.new
    )
    without_partial_double_verification do
      allow(view).to receive(:product).and_return(product.decorate)
    end
    render
  end
  context 'One Time payment' do
    let(:stripe_checkout_mode) { 'payment' }
    context 'product published, with a program in session selectable mode' do
      let(:session_subscription_mode) { 'selectable' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_css('#select-session-modal', count: 1)
      end
      it 'renders the righ price' do
        expect(rendered).to have_text('120')
      end
    end

    context 'product published, with a program in unique mode' do
      let(:session_subscription_mode) { 'unique' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text(I18n.t('views.products.show.buy_now_cta'))
        expect(rendered).to have_css('#buy-cta-desktop')
        expect(rendered).to have_css('.add-to-cart')
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
      end
    end

    context 'product published, with a group' do
      let(:session_subscription_mode) { 'unique' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text(I18n.t('views.products.show.buy_now_cta'))
        expect(rendered).to have_css('#buy-cta-desktop')
        expect(rendered).to have_css('.add-to-cart')
      end
      it 'renders the righ price' do
        expect(rendered).to have_text('120')
      end
    end
  end
  context 'Subscription' do
    let(:stripe_checkout_mode) { 'subscription' }
    context 'product published, with a program in session selectable mode' do
      let(:session_subscription_mode) { 'selectable' }
      it 'renders the session selectable cta' do
        expect(rendered).to have_css('#select-session-modal', count: 1)
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
        expect(rendered).to have_text('/ mo.')
      end
    end

    context 'product published, with a program in unique mode' do
      let(:session_subscription_mode) { 'unique' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text(I18n.t('views.products.show.subscribe_cta'))
        expect(rendered).to have_css('#buy-cta-desktop')
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
        expect(rendered).to have_text('/ mo.')
      end
    end

    context 'product published, with a group' do
      let(:session_subscription_mode) { 'unique' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text(I18n.t('views.products.show.subscribe_cta'))
        expect(rendered).to have_css('#buy-cta-desktop')
      end

      it 'renders the righ price' do
        expect(rendered).to have_text('120')
        expect(rendered).to have_text('/ mo.')
      end
    end
  end

  context 'Free product' do
    let(:stripe_checkout_mode) { 'free' }
    context 'product published, with a program in session selectable mode' do
      let(:session_subscription_mode) { 'selectable' }
      it 'renders the session selectable cta' do
        expect(rendered).to have_css('#select-session-modal', count: 1)
      end

      # it 'renders the righ price' do
      #   expect(rendered).to have_text('120')
      #   expect(rendered).to have_text('free')
      # end
    end

    context 'product published, with a program in unique mode' do
      let(:session_subscription_mode) { 'unique' }

      it 'renders the right ctas and text' do
        expect(rendered).to have_text(I18n.t('views.products.show.free_subscribe_cta'))
        expect(rendered).to have_css('#buy-cta-desktop')
      end

      # it 'renders the righ price' do
      #   expect(rendered).to have_text('120')
      #   expect(rendered).to have_text('free')
      # end
    end

    context 'product published, with a group' do
      let(:session_subscription_mode) { 'unique' }
      it 'renders the right ctas and text' do
        expect(rendered).to have_text(I18n.t('views.products.show.free_subscribe_cta'))
        expect(rendered).to have_css('#buy-cta-desktop')
      end

      # it 'renders the righ price' do
      #   expect(rendered).to have_text('120')
      #   expect(rendered).to have_text('free')
      # end
    end
  end
end
