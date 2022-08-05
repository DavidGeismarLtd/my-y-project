require 'rails_helper'

RSpec.describe LmsItemRegistrationService do
  describe '.call' do
    I18n.locale = :fr
    let(:account) { create(:account, :with_global_config, :with_fr_language) }
    let(:shop) { create(:shop, account: account) }
    let(:customer) { create(:user, :customer, account: account) }
    let(:product) { create(:product, account: account, learning_item: learning_item) }
    let(:stripe_event) { create(:stripe_event, account: account) }
    let(:payment_transaction) do
      create(:payment_transaction, account: account, stripe_event: stripe_event, user: customer, shop: shop)
    end
    let(:user_locale) { :en }
    let(:program) { create(:program, account: account) }

    subject do
      LmsItemRegistrationService.call(
        user: customer,
        learning_item_global_id: learning_item.to_global_id.to_s,
        payment_transaction: payment_transaction,
        product_id: product.id
      )
    end
    before do
      allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(nil)
      allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(nil)
    end
    context 'learning_item is a session' do
      let(:author) { create(:author, account: account) }
      let(:program) { create(:program, author: author, account: account) }
      let(:learning_item) { create(:session, account: account, program: program) }

      it 'creates a new registration' do
        allow_any_instance_of(Session).to receive(:fully_booked_on_lms?).and_return(false)
        subject
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.session.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end

      context 'session is fully booked' do
        before do
          allow_any_instance_of(Session).to receive(:fully_booked_on_lms?).and_return(true)
          allow(Stripe::RefundProductService).to receive(:call).and_return(nil)
        end
        it 'calls Stripe RefundProductService' do
          expect(Stripe::RefundProductService).to receive(:call)
            .with(
              product_id: product.id,
              learning_item_global_id: learning_item.to_global_id.to_s,
              user_id: customer.id,
              payment_transaction_id: payment_transaction.id
            )
          subject
        end
      end

      context 'session end date is passed' do
        before do
          allow_any_instance_of(Session).to receive(:fully_booked_on_lms?).and_return(false)
          allow_any_instance_of(Registration).to receive(:add_user_to_learning_item_on_lms).and_raise(
            Learning360::ApiResponseError, 'program_session_finished'
          )
          allow(RegistrationFailureMailer).to receive(:with).and_return(nil)
        end
        it 'calls RegistrationFailureMailer' do
          expect(RegistrationFailureMailer).to receive(:with)
            .with(
              registration: an_instance_of(Registration),
              failure_reason: 'program_session_finished'
            )
          expect { subject }.to raise_error(Learning360::ApiResponseError, 'program_session_finished')
        end
      end

      context 'product is linked to a program' do
        let(:program) { create(:program, author: author, account: account) }
        let(:product) { create(:product, account: account, learning_item: program) }
        let!(:open_for_registration_session) do
          create(
            :session,
            account: account,
            program: program,
            lms_data: {
              startDate: 1.day.from_now.iso8601(3),
              endDate: 2.month.from_now.iso8601(3)
            }
          )
        end
        it 'creates a new registration with the open for registration session' do
          allow_any_instance_of(Session).to receive(:fully_booked_on_lms?).and_return(false)
          subject
          expect(Registration.last.user.id).to eq(customer.id)
          expect(Registration.last.session.id).to eq(open_for_registration_session.id)
          expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
        end
      end
    end
    context 'learning_item is a group' do
      let(:learning_item) { create(:group, account: account) }
      it 'creates a new registration' do
        subject
        expect(Registration.last.user.id).to eq(customer.id)
        expect(Registration.last.group.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction.id).to eq(payment_transaction.id)
      end
    end
  end
end
