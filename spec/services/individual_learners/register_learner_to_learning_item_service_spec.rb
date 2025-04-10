# spec/services/learning_management_systems/register_learner_to_learning_item_service_spec.rb

require 'rails_helper'

RSpec.describe LearningManagementSystems::RegisterLearnerToLearningItemService, type: :service do
  let(:learner)             { instance_double('User', account:) }
  let(:account)             do
    instance_double('Account', lms_type_rise_up?: account_uses_rise_up, payment_processor_stripe?: false,
                               payment_processor_paystack?: false)
  end
  let(:product)             { instance_double('Product', product_access_period_in_days:, activation_date: nil) }
  let(:learning_item)       { instance_double('LearningItem') }
  let(:payment_transaction) do
    instance_double('PaymentTransaction', id: 123, stripe_event: nil,
                                          stripe_checkout_session: { 'id' => 'test_stripe_session' }, paystack_data: { 'reference' => 'test_paystack_ref' })
  end
  let(:organization_credit) { instance_double('OrganizationCredit', id: 999) }
  let(:subscription)        { instance_double('Subscription', id: 987) }
  let(:invoice)             { instance_double('Invoice', id: 555) }

  let(:account_uses_rise_up) { false }
  let(:product_access_period_in_days) { nil } # Will vary in tests
  let(:rationale) { 'item_purchased' }

  # We'll stub Registration and related calls
  let(:registration) do
    instance_double(
      'Registration',
      payment_transaction: payment_transaction_for_registration,
      is_for_a_fully_booked_learning_item?: false
    )
  end
  let(:payment_transaction_for_registration) { payment_transaction }

  # Subject under test
  subject(:service_call) do
    described_class.call(
      learner:,
      learning_item:,
      product:,
      payment_transaction:,
      organization_credit:,
      subscription:,
      rationale:,
      invoice:
    )
  end

  # -- Common Stubs and Mocks --
  before do
    # Stub new registration
    allow(Registration).to receive(:new).and_return(registration)
    # Save succeeds unless we specifically want it to fail
    allow(registration).to receive(:save!).and_return(true)
    # By default, fully booked is false; can be overridden in each context
    allow(registration).to receive(:is_for_a_fully_booked_learning_item?).and_return(false)
    allow(registration).to receive(:grant_access!)

    # We'll assume there's no valid organization credit unless tested
    allow(OrganizationCredit).to receive(:find_by).and_return(nil)

    # Stub broadcast and mailing
    allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
    allow(RegistrationFailureMailer).to receive_message_chain(:with, :recap, :deliver)
    allow(Sentry).to receive(:capture_exception)

    # Stub the Stripe::RefundProductService
    allow(Stripe::RefundProductService).to receive(:call)
  end

  describe '#call' do
    context 'when registration is successful (happy path)' do
      it 'creates and saves a registration' do
        service_call
        expect(Registration).to have_received(:new)
        expect(registration).to have_received(:save!)
      end

      it 'grants access on the registration' do
        service_call
        expect(registration).to have_received(:grant_access!).with(
          stripe_event: payment_transaction&.stripe_event,
          rationale:
        )
      end

      it 'does not refund the learner' do
        service_call
        expect(Stripe::RefundProductService).not_to have_received(:call)
      end

      it 'does not send a registration failure email' do
        service_call
        expect(RegistrationFailureMailer).not_to have_received(:with)
      end

      it 'does not capture an error in Sentry' do
        service_call
        expect(Sentry).not_to have_received(:capture_exception)
      end
    end

    context 'when the learning item is fully booked' do
      before do
        allow(registration).to receive(:is_for_a_fully_booked_learning_item?).and_return(true)
      end

      it 'raises FullyBookedLearningItemError and rescues it' do
        expect { service_call }.not_to raise_error # because the service rescues it
      end

      it 'calls refund_learner!' do
        service_call
        expect(Stripe::RefundProductService).to have_received(:call).with(
          payment_transaction:,
          product:,
          learning_item:,
          user: learner
        )
      end
    end

    context 'when an LMS API error occurs' do
      # We'll pick one of the rescued errors (e.g., ::Learning360::ApiResponseError)
      let(:mock_error) { ::Learning360::ApiResponseError.new('API failure') }

      before do
        # Force an error inside create_registration! or after
        allow(registration).to receive(:save!).and_raise(mock_error)
      end

      it 'rescues the error and sends a registration failure email' do
        expect { service_call }.to raise_error(mock_error.class, 'API failure')

        expect(RegistrationFailureMailer).to have_received(:with).with(
          registration:,
          failure_reason: 'API failure'
        )
      end

      it 'captures the error in Sentry' do
        expect { service_call }.to raise_error(mock_error.class)
        expect(Sentry).to have_received(:capture_exception).with(mock_error)
      end
    end

    context 'when product_access_period_in_days is positive and account uses RiseUp' do
      let(:product_access_period_in_days) { 30 }
      let(:account_uses_rise_up) { true }

      before do
        # We'll stub the RiseUp update call
        allow(::LearningManagementSystems::RiseUp::UpdateUserSuspendDateService).to receive(:call)
      end

      it 'calls UpdateUserSuspendDateService' do
        service_call
        expect(::LearningManagementSystems::RiseUp::UpdateUserSuspendDateService).to have_received(:call).with(
          user: learner,
          product_access_period_in_days: 30,
          activation_date: nil
        )
      end
    end

    context 'when product_access_period_in_days is nil or zero' do
      let(:product_access_period_in_days) { 0 }
      let(:account_uses_rise_up) { true }

      before do
        allow(::LearningManagementSystems::RiseUp::UpdateUserSuspendDateService).to receive(:call)
      end

      it 'does not call UpdateUserSuspendDateService' do
        service_call
        expect(::LearningManagementSystems::RiseUp::UpdateUserSuspendDateService).not_to have_received(:call)
      end
    end

    context 'broadcasting registration for payment transaction' do
      context 'when the registration has a payment_transaction' do
        before do
          allow(account).to receive(:payment_processor_stripe?).and_return(true)
        end

        it 'broadcasts Turbo Stream replace' do
          service_call
          expect(Turbo::StreamsChannel).to have_received(:broadcast_replace_to).with(
            "payment_transaction_#{payment_transaction.stripe_checkout_session['id']}",
            target: "registration_created_#{payment_transaction.stripe_checkout_session['id']}",
            partial: 'static_pages/link_to_learning_item',
            locals: { registration: }
          )
        end
      end

      context 'when the registration does not have a payment_transaction' do
        let(:payment_transaction_for_registration) { nil }

        it 'does not broadcast' do
          service_call
          expect(Turbo::StreamsChannel).not_to have_received(:broadcast_replace_to)
        end
      end
    end

    context 'when organization credit is present' do
      # Our service checks `valid_organization_credit` in `create_registration!`.
      let(:organization_credit_record) { instance_double('OrganizationCredit', update: true) }
      before do
        allow(OrganizationCredit).to receive(:find_by).and_return(organization_credit_record)
      end

      it 'updates the organization credit as used' do
        service_call
        expect(organization_credit_record).to have_received(:update).with(
          status: 'used',
          used_at: kind_of(Time)
        )
      end
    end
  end
end
