require 'rails_helper'

RSpec.describe Stripe::FindOrCreateCustomerService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
    end
    let(:stripe_test_customer_id) { nil }
    let(:stripe_live_customer_id) { nil }
    let(:billable) do
      create(
        :user,
        account:,
        email: 'remigaillard@gmail.com',
        last_name: 'Gaillard',
        first_name: 'Remi',
        stripe_test_customer_id:,
        stripe_live_customer_id:
      )
    end
    let(:subject) do
      Stripe::FindOrCreateCustomerService.call(
        billable:,
        stripe_mode:
      )
    end

    before do
      allow(Stripe::Customer).to receive(:create).and_return(OpenStruct.new(id: 'some-customer-stripe-id'))
    end

    context 'does not have a stripe id' do
      context 'in test mode' do
        let(:stripe_mode) { 'test' }
        it 'creates the customer on stripe test mode' do
          expect(Stripe::Customer).to receive(:create).with({
                                                              email: 'remigaillard@gmail.com',
                                                              name: 'Remi Gaillard',
                                                              preferred_locales: [account.default_language_code],
                                                              address: { city: nil, country: nil, line1: nil,
                                                                         line2: nil, postal_code: nil }
                                                            },
                                                            {
                                                              api_key: ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY',
                                                                                 nil),
                                                              stripe_account: 'acct_1Lc8s1AR2BXLFdw0'
                                                            })
          subject
        end
        it 'updates the billable stripe_test_customer_id' do
          expect { subject }.to change(billable, :stripe_test_customer_id).from(nil).to('some-customer-stripe-id')
        end
      end

      context 'in live mode' do
        let(:stripe_mode) { 'live' }
        it 'creates the customer on stripe live mode' do
          expect(Stripe::Customer).to receive(:create).with({
                                                              email: 'remigaillard@gmail.com',
                                                              name: 'Remi Gaillard',
                                                              preferred_locales: [account.default_language_code],
                                                              address: { city: nil, country: nil, line1: nil,
                                                                         line2: nil, postal_code: nil }
                                                            },
                                                            {
                                                              api_key: ENV.fetch('STRIPE_PLATFORM_SECRET_KEY', nil),
                                                              stripe_account: 'acct_1Lc8s1AR2BXLFdw0'
                                                            })
          subject
        end
        it 'updates the billable stripe_live_customer_id' do
          expect { subject }.to change(billable, :stripe_live_customer_id).from(nil).to('some-customer-stripe-id')
        end
      end
    end

    context 'when billable does have a stripe_id' do
      context 'in test mode' do
        let(:stripe_test_customer_id) { 'some-test-stripe-id' }
        let(:stripe_mode) { 'test' }
        before do
          allow(Stripe::Customer).to receive(:retrieve).and_return(OpenStruct.new(id: stripe_test_customer_id))
        end
        it 'finds the customer on stripe' do
          expect(Stripe::Customer).to receive(:retrieve).with(
            'some-test-stripe-id',
            {
              api_key: ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY', nil),
              stripe_account: 'acct_1Lc8s1AR2BXLFdw0'
            }
          )
          subject
        end
      end
    end

    context 'in live mode' do
      let(:stripe_live_customer_id) { 'some-live-stripe-id' }
      let(:stripe_mode) { 'live' }
      before do
        allow(Stripe::Customer).to receive(:retrieve).and_return(OpenStruct.new(id: stripe_live_customer_id))
      end
      it 'finds the customer on stripe' do
        expect(Stripe::Customer).to receive(:retrieve).with(
          'some-live-stripe-id',
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_SECRET_KEY', nil),
            stripe_account: 'acct_1Lc8s1AR2BXLFdw0'
          }
        )
        subject
      end
    end
  end
end
