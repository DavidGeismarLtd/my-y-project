# spec/services/paystack/fetch_payment_page_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::FetchPaymentPageService do
  let(:account) { instance_double('Account') }
  let(:page_url) { 'https://paystack.com/pay/sample_page_id' }
  let(:payment_mode) { 'test' }
  let(:paystack_client) { instance_double('Paystack::ClientService') }
  let(:paystack_page) { instance_double('PaystackPage', id: 'sample_page_id') }

  subject(:service_call) do
    described_class.call(
      account:,
      page_url:,
      payment_mode:
    )
  end

  before do
    allow(::Paystack::ClientService).to receive(:call).with(account, payment_mode).and_return(paystack_client)
    allow(paystack_client).to receive(:retrieve_page).with('sample_page_id').and_return(paystack_page)
  end

  describe '#call' do
    it 'calls Paystack::ClientService with the correct parameters' do
      service_call
      expect(::Paystack::ClientService).to have_received(:call).with(account, payment_mode)
    end

    it 'retrieves the payment page using Paystack client' do
      service_call
      expect(paystack_client).to have_received(:retrieve_page).with('sample_page_id')
    end

    it 'returns the retrieved Paystack page' do
      expect(service_call).to eq(paystack_page)
    end
  end

  describe '#page_id' do
    it 'extracts the correct page ID from the URL' do
      service = described_class.new(account:, page_url:, payment_mode:)
      expect(service.page_id).to eq('sample_page_id')
    end
  end
end
