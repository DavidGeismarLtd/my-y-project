# spec/services/paystack/transactions/initialize_service_spec.rb
require 'rails_helper'

RSpec.describe Paystack::Transactions::InitializeService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_usd) }
  let(:user) { create(:user, email: 'johndoe@gmail.com', account:) }
  let(:product1) do
    create(:product, account:, default_price_without_tax_cents: 500,
                     acquisition_mode: product1_acquisition_mode, paystack_test_plan_id: 'PLN_123456')
  end
  let(:product2) do
    create(:product, account:, default_price_without_tax_cents: 400,
                     acquisition_mode: product2_acquisition_mode)
  end
  let(:cart) do
    [
      {
        product_id: product1.id,
        quantity: 1
      },
      {
        product_id: product2.id,
        quantity: 1
      }
    ]
  end

  let(:product1_acquisition_mode) { 'payment' }
  let(:product2_acquisition_mode) { 'payment' }

  let(:service) do
    described_class.new(
      account:,
      user:,
      cart:,
      payment_mode: 'test',
      currency: 'USD'
    )
  end

  before do
    I18n.locale = :en
    allow_any_instance_of(Paystack::Client).to receive(:initialize_transaction).and_return(double(authorization_url: 'https://paystack.com/authorize'))
  end
  it 'initializes a paystack transaction' do
    expect_any_instance_of(Paystack::Client).to receive(:initialize_transaction)
    service.call
  end

  it 'returns the authorization url' do
    expect(service.call).to eq('https://paystack.com/authorize')
  end

  it 'calls initialize transaction with the right metadata' do
    expect_any_instance_of(Paystack::Client).to receive(:initialize_transaction).with(hash_including(
                                                                                        metadata: {
                                                                                          user_locale: :en,
                                                                                          user_id: user.id,
                                                                                          products: cart.to_json,
                                                                                          account_id: account.id
                                                                                        }
                                                                                      ))
    service.call
  end

  context "when the acquisition mode is 'payment'" do
    it 'calls initialize transaction with payment params' do
      expect_any_instance_of(Paystack::Client).to receive(:initialize_transaction).with(hash_including(
                                                                                          amount: 900,
                                                                                          plan: nil,
                                                                                          email: 'johndoe@gmail.com',
                                                                                          currency: 'USD'
                                                                                        ))
      service.call
    end
  end

  context "when the acquisition mode is 'plan'" do
    before do
      allow_any_instance_of(Paystack::Client).to receive(:retrieve_plan).with('PLN_123456').and_return(double(plan_code: 'PLN_123456'))
    end
    let(:product1_acquisition_mode) { 'subscription' }
    it 'calls initialize transaction with plan params' do
      expect_any_instance_of(Paystack::Client).to receive(:initialize_transaction).with(hash_including({
                                                                                                         amount: nil,
                                                                                                         plan: 'PLN_123456',
                                                                                                         email: 'johndoe@gmail.com',
                                                                                                         currency: 'USD'
                                                                                                       }))
      service.call
    end
    it 'fetches the plan code' do
      expect_any_instance_of(Paystack::Client).to receive(:retrieve_plan)
      service.call
    end
  end
end
