require 'rails_helper'

RSpec.describe CartCtaComponent, type: :component do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:user) { create(:user, account:) }
  let(:product) { create(:product, account:) }
  let(:learning_item) { create(:three_sixty_learning_group, account:) }
  let(:current_cart_has_product) { true }
  let(:extra_html_klasses) { nil }
  let(:html_id) { nil }
  let(:component) do
    described_class.new(
      product:,
      user:,
      learning_item:,
      current_cart_has_product:,
      extra_html_klasses:,
      html_id:
    )
  end

  describe '#render?' do
    context 'when user is an organization manager or product is free' do
      before do
        allow(user).to receive(:organization_manager?).and_return(true)
        allow(product).to receive(:stripe_checkout_mode_free?).and_return(true)
      end

      it 'returns false' do
        expect(component.render?).to be_falsey
      end
    end
  end

  describe '#cta_text' do
    context 'when current cart has product' do
      let(:current_cart_has_product) { true }

      before do
        render_inline(component)
      end

      it 'returns the access text' do
        expect(component.cta_text).to eq(I18n.t('ctas.cart.access'))
      end
    end

    context 'when current cart does not have product' do
      let(:current_cart_has_product) { false }

      it 'returns the add text' do
        expect(component.cta_text).to eq(I18n.t('ctas.cart.add'))
      end
    end
  end

  describe '#cta_link' do
    before do
      render_inline(component)
    end
    context 'when current cart has product' do
      let(:current_cart_has_product) { true }

      it 'returns the cart path' do
        expect(component.cta_link).to eq(Rails.application.routes.url_helpers.cart_path)
      end
    end

    context 'when current cart does not have product' do
      let(:current_cart_has_product) { false }

      it 'returns the add to cart path with checkout params' do
        expect(component.cta_link).to eq(Rails.application.routes.url_helpers.add_to_cart_path(checkout: component.send(:checkout_params)))
      end
    end
  end

  describe '#html_klasses' do
    context 'when extra_html_klasses is nil' do
      let(:extra_html_klasses) { nil }

      it 'returns default html klasses' do
        expect(component.html_klasses.strip).to eq('btn btn-tertiary mb-2')
      end
    end

    context 'when extra_html_klasses is not nil' do
      let(:extra_html_klasses) { 'extra-klass' }

      it 'returns default html klasses concatenated with extra_html_klasses' do
        expect(component.html_klasses).to eq("#{component.send(:default_html_klasses)} #{extra_html_klasses}")
      end
    end
  end
end
