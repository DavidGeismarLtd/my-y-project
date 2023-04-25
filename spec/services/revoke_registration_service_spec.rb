require 'rails_helper'

# TODO: remove user from groups for moodle and rise_up
RSpec.describe RevokeRegistrationService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_fr_language, :with_shop, lms_type:)
    end
    let(:stripe_event) { create(:stripe_event, account:) }
    let(:stripe_cancel_event) do
      create(
        :stripe_event,
        :cancelation_event,
        account:,
        stripe_event_id: 'subscription_id'
      )
    end
    let(:product) do
      create(:product, account:)
    end
    let(:user) do
      create(:user, account:)
    end
    let(:payment_transaction) do
      create(:payment_transaction, account:, user:, shop: account.shop, stripe_event:)
    end
    let(:registration) do
      create(
        :registration,
        account:,
        payment_transaction:,
        product:,
        user:,
        stripe_subscription_id: 'subscription_id',
        learning_item_type:,
        learning_item_id: learning_item.id
      )
    end
    before do
      I18n.locale = :fr
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    end
    context 'three_sixty_learning' do
      let(:lms_type) { 'three_sixty_learning' }
      context 'learning_item is a group' do
        let(:learning_item) do
          create(:group, account:)
        end
        let(:learning_item_type) { 'ThreeSixtyLearning::Group' }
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
          create(:author, account:)
        end
        let(:program) do
          create(:program, account:, author:)
        end
        let(:learning_item) do
          create(:session, account:, program:)
        end
        let(:learning_item_type) { 'ThreeSixtyLearning::Session' }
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

    context 'rise_up' do
      let(:lms_type) { 'rise_up' }

      context 'learning_item is a rise_up group' do
        let(:learning_item) do
          create(:rise_up_group, account:)
        end
        let(:learning_item_type) { 'RiseUp::Group' }
        before do
          allow_any_instance_of(RiseUp::Client).to receive(:unregister_users_to_group).and_return(nil)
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

      context 'learning item is a training' do
        let(:learning_item) do
          create(:rise_up_training, account:)
        end
        let(:learning_item_type) { 'RiseUp::Training' }
        before do
          allow_any_instance_of(RiseUp::Client).to receive(:delete_training_subscription).and_return(nil)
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

      context 'learning item is a session_group' do
        let(:rise_up_training) do
          create(:rise_up_training, account:)
        end
        let(:learning_item) do
          create(:rise_up_session_group, account:, training: rise_up_training)
        end
        let(:learning_item_type) { 'RiseUp::SessionGroup' }
        before do
          allow_any_instance_of(RiseUp::Client).to receive(:delete_session_group_subscription).and_return(nil)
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
end
