require 'rails_helper'

RSpec.describe Stripe::ConstructHeadersService do
  let(:account) do
    double('Account', stripe_account: { 'id' => 'acc_123' }, stripe_platform_test_secret_key?: false,
                      stripe_account_kind_connected?: true, stripe_account_mode_test?: false)
  end
  let(:checkout_session) { { 'id' => 'cs_123' } }
  let(:service) { described_class.new(account:, checkout_session:, requested_mode: 'test') }

  describe '#call' do
    subject { service.call }

    before do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with('STRIPE_PLATFORM_TEST_SECRET_KEY').and_return('sk_test')
    end

    it 'returns correct stripe headers' do
      expect(subject).to eq({
                              stripe_account: 'acc_123',
                              api_key: 'sk_test'
                            })
    end
  end

  describe '#stripe_account_id' do
    subject { service.send(:stripe_account_id) }

    it 'returns correct stripe account id' do
      expect(subject).to eq('acc_123')
    end
  end

  describe '#platform_stripe_account_id' do
    subject { service.send(:platform_stripe_account_id) }

    before do
      allow(ENV).to receive(:fetch).with('STRIPE_PLATFORM_ACCOUNT_ID').and_return('pa_123')
    end

    it 'returns correct platform stripe account id' do
      expect(subject).to eq('pa_123')
    end
  end

  describe '#stripe_platform_secret_key_env_var' do
    subject { service.send(:stripe_platform_secret_key_env_var) }

    it 'returns correct platform stripe secret key' do
      expect(subject).to eq('STRIPE_PLATFORM_TEST_SECRET_KEY')
    end
  end

  describe '#payment_mode' do
    subject { service.send(:payment_mode) }

    it 'returns correct payment mode' do
      expect(subject).to eq('test')
    end
  end

  describe '#account_mode' do
    subject { service.send(:account_mode) }

    it 'returns correct account mode' do
      expect(subject).to eq('live')
    end
  end

  describe '#checkout_session_mode' do
    subject { service.send(:checkout_session_mode) }

    it 'returns correct checkout session mode' do
      expect(subject).to eq('live')
    end
  end
end
