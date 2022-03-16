require 'rails_helper'

RSpec.describe RevokeRegistrationService do
  describe '.call' do
    let(:account) { create(:account) }
    let(:shop) { create(:shop, account: account) }
    let!(:global_config) { create(:global_config, account: account) }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:stripe_cancel_event) do
      create(
        :stripe_event,
        :cancelation_event,
        account: account,
        stripe_event_id: 'subscription_id'
      )
    end
    let(:product) do
      create(:product, account: account)
    end
    let(:user) do
      create(:user, account: account)
    end
    let(:payment_transaction) do
      create(:payment_transaction, account: account, user: user, shop: shop, stripe_event: stripe_event)
    end
    let(:registration) do
      create(
        :registration,
        account: account,
        payment_transaction: payment_transaction,
        product: product,
        user: user,
        stripe_subscription_id: 'subscription_id',
        learning_item_type: learning_item_type,
        learning_item_id: learning_item.id
      )
    end
    context 'learning_item is a group' do
      let(:learning_item) do
        create(:group, account: account)
      end
      let(:learning_item_type) { 'Group' }
      before do
        allow_any_instance_of(Learning360::Client).to receive(:remove_user_from_group).and_return(nil)
      end
      it 'revoke access to the group' do
        expect_any_instance_of(Registration).to receive(:revoke_access!).and_return(nil)
        registration
        described_class.call(
          'subscription_id',
          stripe_cancel_event.id
        )
      end
      it 'should update the registration' do
        registration
        described_class.call(
          'subscription_id',
          stripe_cancel_event.id
        )
        registration.reload
        expect(registration.stripe_revokation_event_id).to eq stripe_cancel_event.id
        expect(registration.access_status).to eq('revoked')
        expect(registration.revoked_at).to be_truthy
      end
    end

    context 'learning item is a session' do
      let(:author) do
        create(:author, account: account)
      end
      let(:program) do
        create(:program, account: account, author: author)
      end
      let(:learning_item) do
        create(:session, account: account, program: program)
      end
      let(:learning_item_type) { 'Session' }
      before do
        allow_any_instance_of(Learning360::Client).to receive(:remove_user_from_session).and_return(nil)
      end
      it 'revoke access to the session' do
        expect_any_instance_of(Registration).to receive(:revoke_access!).and_return(nil)
        registration
        described_class.call(
          'subscription_id',
          stripe_cancel_event.id
        )
      end
      it 'should update the registration' do
        registration
        described_class.call(
          'subscription_id',
          stripe_cancel_event.id
        )
        registration.reload
        expect(registration.stripe_revokation_event_id).to eq stripe_cancel_event.id
        expect(registration.access_status).to eq('revoked')
        expect(registration.revoked_at).to be_truthy
      end
    end
  end
end
