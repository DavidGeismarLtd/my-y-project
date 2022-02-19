require 'rails_helper'

RSpec.describe HandleProductsService do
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
      HandleProductsService.new(
        user_id: customer.id,
        session_ids: session_ids,
        payment_transaction_id: payment_transaction.id,
        user_locale: user_locale
      )
    end

    context 'with one product' do
      expect(LmsItemRegistrationService).to receive(:new).with.once
    end
    context 'with two products' do
      expect(LmsItemRegistrationService).to receive(:new).with.twice
    end

    context 'with one product associated to a group' do
      expect(LmsItemRegistrationService).to receive(:new).with(item_global_id: 'group/')
    end
    context 'with one product associated to a program' do
      expect(LmsItemRegistrationService).to receive(:new).with(item_global_id: 'program/')
    end
    context 'with one product associated to a session' do
      expect(LmsItemRegistrationService).to receive(:new).with(item_global_id: 'session/')
    end

    context 'with a product with a deactivation user date' do
      expect(user.account.lms_client).to_receive(:update_user).with('random_360_id', { toDeactivateAt: '2022:12:19' })
    end
  end
end
