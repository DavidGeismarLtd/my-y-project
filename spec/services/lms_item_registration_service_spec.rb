require 'rails_helper'

RSpec.describe LmsItemRegistrationService do
  describe '.perform' do
    let(:account) { create(:account, :with_global_config) }
    let(:shop) { create(:shop, account: account) }
    let(:customer) { customer }
    let(:sessions) { create_list(:session, 2) }
    let(:session_ids) { sessions.map(&:id).join(',') }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:payment_transaction) do
      create(:payment_transaction, account: account, stripe_event: stripe_event, user: customer, shop: shop)
    end
    let(:user_locale) { :en }
    let(:program) { create(:program, account: account) }

    subject do
      LmsItemRegistrationService.new(
        user_id: customer.id,
        session_ids: session_ids,
        payment_transaction_id: payment_transaction.id,
        user_locale: user_locale
      )
    end

    context 'item is a program' do
      it 'creates a new registration' do
        expect(Registration.last.user.id).to eq(user.id)
        expect(Registration.last.session.id).to eq(session.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
    context 'item is a session' do
      it 'creates a new registration' do
        expect(Registration.last.user.id).to eq(user.id)
        expect(Registration.last.session.id).to eq(session.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
    context 'item is a group' do
      it 'creates a new registration' do
        expect(Registration.last.user.id).to eq(user.id)
        expect(Registration.last.group.id).to eq(session.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
  end
end
