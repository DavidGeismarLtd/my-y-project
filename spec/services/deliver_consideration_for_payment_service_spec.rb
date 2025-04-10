# spec/services/deliver_consideration_for_payment_service_spec.rb
require 'rails_helper'

RSpec.describe DeliverConsiderationForPaymentService do
  let(:user) { instance_double('User') }
  let(:account) { instance_double('Account') }
  let(:products_learning_items) { { course_id: 1, module_ids: [2, 3] } }
  let(:locale) { 'fr' }
  let(:payment_transaction) { instance_double('PaymentTransaction') }
  let(:subscription) { instance_double('Subscription') }
  let(:registration_request) { instance_double('RegistrationRequest', update: true) }
  let(:default_rationale) { 'item_purchased' }
  let(:custom_rationale) { 'custom_reason' }

  # Default subject using a rationale value that can be overridden
  subject(:service_call) do
    described_class.call(
      user: user,
      account: account,
      products_learning_items: products_learning_items,
      locale: locale,
      payment_transaction: payment_transaction,
      subscription: subscription,
      registration_request: registration_request,
      rationale: rationale_param
    )
  end

  before do
    allow(::DeliverAccessOrSeatsService).to receive(:call)
  end

  context 'when a registration_request is provided' do
    let(:rationale_param) { default_rationale }

    it 'updates the registration_request status to "payment_completed"' do
      service_call
      expect(registration_request).to have_received(:update).with(status: "payment_completed")
    end

    it 'calls DeliverAccessOrSeatsService with the correct parameters' do
      service_call
      expect(::DeliverAccessOrSeatsService).to have_received(:call).with(
        user: user,
        account: account,
        locale: locale,
        products_learning_items: products_learning_items,
        payment_transaction: payment_transaction,
        subscription: subscription,
        registration_request: registration_request,
        rationale: default_rationale
      )
    end
  end

  context 'when no registration_request is provided' do
    let(:rationale_param) { default_rationale }
    subject(:service_call) do
      described_class.call(
        user: user,
        account: account,
        products_learning_items: products_learning_items,
        locale: locale,
        payment_transaction: payment_transaction,
        subscription: subscription,
        registration_request: nil,
        rationale: rationale_param
      )
    end

    it 'does not attempt to update any registration_request' do
      service_call
      # In this case, we only check that DeliverAccessOrSeatsService is called with registration_request: nil
      expect(::DeliverAccessOrSeatsService).to have_received(:call).with(
        user: user,
        account: account,
        locale: locale,
        products_learning_items: products_learning_items,
        payment_transaction: payment_transaction,
        subscription: subscription,
        registration_request: nil,
        rationale: default_rationale
      )
    end
  end

  context 'when a custom rationale is provided' do
    let(:rationale_param) { custom_rationale }

    it 'passes the custom rationale to DeliverAccessOrSeatsService' do
      service_call
      expect(::DeliverAccessOrSeatsService).to have_received(:call).with(
        user: user,
        account: account,
        locale: locale,
        products_learning_items: products_learning_items,
        payment_transaction: payment_transaction,
        subscription: subscription,
        registration_request: registration_request,
        rationale: custom_rationale
      )
    end
  end
end
