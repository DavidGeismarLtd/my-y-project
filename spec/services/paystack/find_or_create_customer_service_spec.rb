require 'rails_helper'

RSpec.describe Paystack::FindOrCreateCustomerService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_usd) }
  let(:billable) { create(:user, account:) }
  let(:service) { described_class.new(billable:, paystack_mode: 'test') }

  before do
    allow_any_instance_of(Paystack::Client).to receive(:create_customer).and_return(double(id: '1234'))
    allow_any_instance_of(Paystack::Client).to receive(:update_customer).and_return(double(id: '1234'))
    allow_any_instance_of(Paystack::Client).to receive(:retrieve_customer).and_return(double(id: '1234'))
  end

  it 'updates the billable with the paystack customer id in the right mode' do
    expect(billable).to receive(:update!).with(paystack_test_customer_id: '1234')
    service.call
  end

  it 'returns the paystack customer id' do
    expect(service.call).to eq('1234')
  end

  context 'when billable has a paystack test customer id' do
    before do
      allow(billable).to receive(:paystack_test_customer_id).and_return('1234')
    end
    context 'when billing details are present' do
      it 'updates the paystack customer with the billing details' do
        expect_any_instance_of(Paystack::Client).to receive(:update_customer).with(
          '1234',
          {
            email: billable.billing_detail&.billable_email,
            first_name: billable.billing_detail.first_name,
            last_name: billable.billing_detail.last_name,
            phone: billable.billing_detail&.billable_phone,
            metadata: {
              company_name: billable.billing_detail&.company_name,
              tax_number: billable.billing_detail&.tax_number,
              company_number: billable.billing_detail&.company_number,
              preferred_locales: [account.default_language_code],
              address: {
                line1: billable.billing_detail&.line_1,
                line2: billable.billing_detail&.line_2,
                city: billable.billing_detail&.city,
                postal_code: billable.billing_detail&.postal_code,
                country: billable.billing_detail&.country
              }
            }
          }
        )
        service.call
      end
    end

    context 'when billing details are not present' do
      before do
        allow(billable).to receive(:billing_detail).and_return(nil)
      end
      it 'retrieves the paystack customer' do
        expect_any_instance_of(Paystack::Client).to receive(:retrieve_customer).with('1234')
        service.call
      end
    end
  end

  context 'when billable does not have a paystack test customer id' do
    it 'creates a paystack customer' do
      expect_any_instance_of(Paystack::Client).to receive(:create_customer)
      service.call
    end
  end
end
