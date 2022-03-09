require 'rails_helper'

RSpec.xdescribe StripeSessionsCreator do
  describe '.perform' do
    let!(:account) { create(:account, :with_global_config) }
    let(:checkout_type) { checkout_type }
    let(:shop) { create(:shop, account: account) }
    let(:user) { create(:user, account: account) }
    let(:cart) {}
    let(:payment_transaction) { create(:payment_transaction, account: account, user: user, shop: shop) }
    subject do
      described_class.new(invoice)
    end

    context 'checkout type cart' do
      let(:checkout_type) { 'cart' }
      context 'with a single group product' do
      end
      context 'with a single program product' do
      end
      context 'with a single session product' do
      end
      context 'with a program, session, group, product' do
      end

      context 'with a one time payment product' do
      end
      context 'with a subscription mode product' do
      end

      context 'with both one time payment product and subscripton mode product' do
      end
    end
    context 'checkout type direct' do
      let(:checkout_type) { 'direct_payment' }
      context 'with a single group product' do
      end
      context 'with a single program product' do
      end
      context 'with a single session product' do
      end
      context 'with a one time payment product' do
      end
      context 'with a subscription mode product' do
      end
    end
  end
end
