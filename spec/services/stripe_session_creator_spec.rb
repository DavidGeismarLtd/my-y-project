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
      context 'with a logged in user' do
        context 'with an empty cart' do
          it 'works' do
            stripe_session = described_class.new(
              user: user,
              account: account,
              cart: cart,
              shop: shop,
              checkout_type: checkout_type
            ).perform
            expect(stripe_session.line_items).to_eq
          end
        end

        context 'with a single item' do
        end
      end

      context 'with a guest user' do
        let(:user) { create(:user, guest: true) }
      end
    end
    context 'checkout type direct' do
      let(:checkout_type) { 'direct' }
      context 'with a user' do
        let(:user) { create(:user) }
      end
      context 'with a guest user' do
        let(:user) { create(:user, guest: true) }
      end
    end
  end
end
