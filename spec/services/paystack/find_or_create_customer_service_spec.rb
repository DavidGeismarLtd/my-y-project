# spec/services/paystack/find_or_create_customer_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::FindOrCreateCustomerService do
  let(:billable) do
    instance_double('User', account:, billing_detail:, paystack_test_customer_id: paystack_customer_id)
  end
  let(:account) { instance_double('Account', default_language_code: 'en') }
  let(:billing_detail) do
    instance_double(
      'BillingDetail',
      billable_email: 'customer@example.com',
      billable_phone: '1234567890',
      first_name: 'John',
      last_name: 'Doe',
      company_name: 'Test Company',
      tax_number: 'TAX123',
      company_number: 'COMP123',
      line_1: '123 Main St',
      line_2: 'Apt 4B',
      city: 'New York',
      postal_code: '10001',
      country: 'US'
    )
  end
  let(:paystack_mode) { 'test' }
  let(:paystack_customer_id) { nil }
  let(:paystack_client) { instance_double('Paystack::ClientService') }
  let(:paystack_customer) { instance_double('PaystackCustomer', id: 'paystack_customer_123') }

  subject(:service_call) { described_class.call(billable:, paystack_mode:) }

  before do
    allow(::Paystack::ClientService).to receive(:call).with(account, paystack_mode).and_return(paystack_client)
    allow(billable).to receive(:update!)
    allow(paystack_client).to receive(:create_customer).and_return(paystack_customer)
    allow(paystack_client).to receive(:retrieve_customer).and_return(paystack_customer)
    allow(paystack_client).to receive(:update_customer).and_return(paystack_customer)
  end

  describe '#call' do
    context 'when the billable has no Paystack customer ID' do
      it 'creates a new Paystack customer' do
        service_call
        expect(paystack_client).to have_received(:create_customer).with(hash_including(email: 'customer@example.com'))
      end

      it 'updates the billable with the new Paystack customer ID' do
        service_call
        expect(billable).to have_received(:update!).with(paystack_test_customer_id: 'paystack_customer_123')
      end
    end

    context 'when the billable has a Paystack customer ID but no billing details' do
      let(:paystack_customer_id) { 'existing_customer_id' }
      let(:billing_detail) { nil }

      it 'retrieves the existing Paystack customer' do
        service_call
        expect(paystack_client).to have_received(:retrieve_customer).with('existing_customer_id')
      end
    end

    context 'when the billable has a Paystack customer ID and billing details' do
      let(:paystack_customer_id) { 'existing_customer_id' }

      it 'updates the Paystack customer with new billing details' do
        service_call
        expect(paystack_client).to have_received(:update_customer).with('existing_customer_id',
                                                                        hash_including(email: 'customer@example.com'))
      end
    end

    it 'returns the Paystack customer ID' do
      expect(service_call).to eq('paystack_customer_123')
    end
  end

  describe 'helper methods' do
    it 'builds the correct Paystack customer params' do
      service = described_class.new(billable:, paystack_mode:)
      expected_params = {
        email: 'customer@example.com',
        first_name: 'John',
        last_name: 'Doe',
        phone: '1234567890',
        metadata: {
          company_name: 'Test Company',
          tax_number: 'TAX123',
          company_number: 'COMP123',
          preferred_locales: ['en'],
          address: {
            line1: '123 Main St',
            line2: 'Apt 4B',
            city: 'New York',
            postal_code: '10001',
            country: 'US'
          }
        }
      }
      expect(service.send(:paystack_customer_params)).to eq(expected_params)
    end
  end
end
