# spec/services/paystack/upsert_plan_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::UpsertPlanService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_usd) }
  let(:product) do
    create(:product, paystack_test_plan_id:, account:, price_recurring_interval: 'month',
                     paystack_product_name: 'My new product', paystack_product_description: 'My product desription', default_price_without_tax_cents: 1000)
  end
  let(:service) do
    described_class.new(product:)
  end

  context 'when the product has a paystack_test_plan_id' do
    let(:paystack_test_plan_id) { 'test_plan_id' }
    before do
      allow_any_instance_of(Paystack::Client).to receive(:update_plan).and_return(double(id: 'test_plan_id'))
    end
    it 'updates the paystack plan' do
      service.call
      expect(product.reload.paystack_test_plan_id).to eq('test_plan_id')
    end

    it 'calls the update_plan method with the right parameters' do
      expect_any_instance_of(Paystack::Client).to receive(:update_plan).with('test_plan_id', {
                                                                               name: 'My new product',
                                                                               description: 'My product desription',
                                                                               amount: 1000,
                                                                               currency: 'USD',
                                                                               interval: 'monthly',
                                                                               send_invoices: false
                                                                             })
      service.call
    end
  end

  context 'when the product does not have a paystack_test_plan_id' do
    let(:paystack_test_plan_id) { nil }
    before do
      allow_any_instance_of(Paystack::Client).to receive(:create_plan).and_return(double(id: 'new_plan_id'))
    end
    it 'creates the paystack plan' do
      service.call
      expect(product.reload.paystack_test_plan_id).to eq('new_plan_id')
    end

    it 'calls the update_plan method with the right parameters' do
      expect_any_instance_of(Paystack::Client).to receive(:create_plan).with({
                                                                               name: 'My new product',
                                                                               description: 'My product desription',
                                                                               amount: 1000,
                                                                               currency: 'USD',
                                                                               interval: 'monthly',
                                                                               send_invoices: false
                                                                             })
      service.call
    end
  end
end
