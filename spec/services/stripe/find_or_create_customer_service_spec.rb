require 'rails_helper'

RSpec.describe Stripe::FindOrCreateCustomerService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config)
    end
    let(:subject) do
      Stripe::FindOrCreateCustomerService.call(
        user:,
        account:,
        stripe_mode:
      )
    end

    context 'does not have a stripe id' do
      context 'in test mode' do
        it 'creates the customer on stripe test mode' do
          expect(Stripe::Customer).to receive(:create).with(
            email: 'remigaillard@gmail.com',
            name: "Remi Gaillard",
            {

            }
          )
        end
        it 'updates the user stripe_id' do
          expect { subject }.to_change(user, :stripe_test_id).from(nil).to("some-stripe-id")
        end
      end

      context 'in live mode' do
        it 'creates the customer on stripe live mode' do
          expect(Stripe::Customer).to receive(:create).with(
          email: 'remigaillard@gmail.com',
          name: "Remi Gaillard",
          {

          }
        )
        end
        it 'updates the user stripe_id' do
          expect { subject }.to_change(user, :stripe_live_id).from(nil).to("some-stripe-id")
        end
      end
    end

    context 'when user does have a stripe_id' do
      context 'in test mode' do
        it 'finds the customer on stripe' do
          expect(Stripe::Customer).to receive(:retrieve).with(
            'some-test-stripe-id'
            {

            }
          )
        end
      end

      context 'in live mode' do
        it 'finds the customer on stripe' do
          expect(Stripe::Customer).to receive(:retrieve).with(
            'some-live-stripe-id'
            {

            }
          )
        end
      end
    end
  end
end
