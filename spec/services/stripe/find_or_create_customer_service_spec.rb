require 'rails_helper'

RSpec.describe Stripe::FindOrCreateCustomerService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config)
    end
    let(:stripe_test_id) { nil }
    let(:stripe_live_id) { nil }
    let(:user) do
      create(:user, account:, stripe_test_id:, stripe_live_id:)
    end
    let(:subject) do
      Stripe::FindOrCreateCustomerService.call(
        user:,
        stripe_mode:
      )
    end

    context 'does not have a stripe id' do
      context 'in test mode' do
        let(:stripe_mode) { 'test' }
        it 'creates the customer on stripe test mode' do
          expect(Stripe::Customer).to receive(:create).with({
                                                              email: 'remigaillard@gmail.com',
                                                              name: 'Remi Gaillard'
                                                            })
          subject
        end
        it 'updates the user stripe_test_id' do
          expect { subject }.to change(user, :stripe_test_id).from(nil).to('some-stripe-id')
        end
      end

      context 'in live mode' do
        let(:stripe_mode) { 'live' }
        it 'creates the customer on stripe live mode' do
          expect(Stripe::Customer).to receive(:create).with({
                                                              email: 'remigaillard@gmail.com',
                                                              name: 'Remi Gaillard'
                                                            })
          subject
        end
        it 'updates the user stripe_live_id' do
          expect { subject }.to change(user, :stripe_live_id).from(nil).to('some-stripe-id')
        end
      end
    end

    context 'when user does have a stripe_id' do
      context 'in test mode' do
        let(:stripe_test_id) { 'some-test-stripe-id' }
        let(:stripe_mode) { 'test' }
        it 'finds the customer on stripe' do
          expect(Stripe::Customer).to receive(:retrieve).with(
            'some-test-stripe-id'
          )
          subject
        end
      end
    end

    context 'in live mode' do
      let(:stripe_live_id) { 'some-live-stripe-id' }
      let(:stripe_mode) { 'live' }
      it 'finds the customer on stripe' do
        expect(Stripe::Customer).to receive(:retrieve).with(
          'some-live-stripe-id'
        )
      end
    end
  end
end
