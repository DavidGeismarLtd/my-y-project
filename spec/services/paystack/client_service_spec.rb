# spec/services/paystack/client_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::ClientService do
  let(:account) { instance_double('Account', global_config:) }
  let(:global_config) { instance_double('GlobalConfig') }
  let(:mode) { 'test' }
  let(:paystack_client) { instance_double('Paystack::Client', init!: true) }

  subject(:service_call) { described_class.call(account, mode) }

  before do
    allow(::Paystack::Client).to receive(:new).and_return(paystack_client)
    allow(global_config).to receive(:test_paystack_public_key).and_return('test_public_key')
    allow(global_config).to receive(:test_paystack_private_key).and_return('test_private_key')
  end

  describe '#call' do
    it 'initializes the Paystack client with the correct keys' do
      service_call
      expect(::Paystack::Client).to have_received(:new).with(
        public_key: 'test_public_key',
        private_key: 'test_private_key'
      )
    end

    it 'calls init! on the Paystack client' do
      service_call
      expect(paystack_client).to have_received(:init!)
    end
  end

  describe 'private key methods' do
    it 'fetches the correct public key from global_config' do
      service_call
      expect(global_config).to have_received(:test_paystack_public_key)
    end

    it 'fetches the correct private key from global_config' do
      service_call
      expect(global_config).to have_received(:test_paystack_private_key)
    end
  end
end
