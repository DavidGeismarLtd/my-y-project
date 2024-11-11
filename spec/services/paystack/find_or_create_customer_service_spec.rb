require 'rails_helper'

RSpec.describe Paystack::FindOrCreateCustomerService do
  let(:billable) { create(:billable) }
  let(:paystack_mode) { 'test' }
  let(:service) { described_class.new(billable:, paystack_mode:) }

  describe '#call' do
    context 'when paystack customer exists' do
      before do
        allow(billable).to receive(:paystack_test_customer_id).and_return('existing_customer_id')
        allow(service).to receive(:retrieve_paystack_customer).and_return(double(id: 'existing_customer_id'))
      end

      it 'retrieves the existing customer' do
        expect(service.call).to eq('existing_customer_id')
      end
    end

    context 'when paystack customer does not exist' do
      before do
        allow(billable).to receive(:paystack_test_customer_id).and_return(nil)
        allow(service).to receive(:create_paystack_customer).and_return(double(id: 'new_customer_id'))
      end

      it 'creates a new customer' do
        expect(service.call).to eq('new_customer_id')
      end
    end
  end

  describe '#update_billable_with_paystack_customer!' do
    let(:paystack_customer) { double(id: 'customer_id') }

    before do
      allow(service).to receive(:paystack_customer).and_return(paystack_customer)
    end

    it 'updates the billable with the paystack customer id' do
      expect(billable).to receive(:update!).with(paystack_test_customer_id: 'customer_id')
      service.send(:update_billable_with_paystack_customer!)
    end
  end
end
