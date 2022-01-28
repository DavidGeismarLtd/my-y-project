require 'rails_helper'

RSpec.describe StripeSessionsCreator do
  describe '.perform' do
    let(:account) { create(:account) }
    let(:checkout_type) { checkout_type }
    let(:shop) { create(:shop, account: account) }
    let(:user) { user }
    let(:cart) {}
    let(:payment_transaction) { create(:payment_transaction, account: account, user: user, shop: shop) }
    subject do
      StripeSessionsCreator.new(invoice)
    end

    context 'checkout type cart' do
      let(:checkout_type) { 'cart' }
      context 'with a logged in user' do
        let(:user) { create(:user) }
        context 'with an empty cart' do
          stripe_session = StripeSessionService.new.perform
          expect(stripe_session.line_items).to_eq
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
