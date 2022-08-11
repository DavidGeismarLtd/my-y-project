require 'rails_helper'
require_relative 'shared_context'

RSpec.describe IndividualLearners::RegisterCustomerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a session' do
      let(:author) { create(:author, account: account) }
      let(:program) { create(:program, author: author, account: account) }
      let(:learning_item) { create(:session, account: account, program: program) }
      context 'session has availabilities' do
        before do
          allow_any_instance_of(Session).to receive(:fully_booked_on_lms?).and_return(false)
        end
        it 'creates a new registration' do
          subject
          expect(Registration.last.user.id).to eq(customer.id)
          expect(Registration.last.session.id).to eq(learning_item.id)
          expect(Registration.last.payment_transaction).to eq(nil)
        end
      end

      context 'session is fully booked' do
        before do
          allow_any_instance_of(Session).to receive(:fully_booked_on_lms?).and_return(true)
          allow(Stripe::RefundProductService).to receive(:call).and_return(nil)
        end
        it 'calls Stripe RefundProductService' do
          expect(Stripe::RefundProductService).to receive(:call)
            .with(
              product: product,
              learning_item: learning_item,
              user: customer,
              payment_transaction: payment_transaction
            )
          subject
        end
      end

      context 'Learning360::ApiResponseError' do
        context 'program_session_finished' do
          before do
            allow_any_instance_of(Session).to receive(:fully_booked_on_lms?).and_return(false)
            allow_any_instance_of(Registration).to receive(:add_user_to_learning_item_on_lms).and_raise(
              Learning360::ApiResponseError, 'program_session_finished'
            )
            allow(RegistrationFailureMailer).to receive(:with).and_return(
              double(
                recap: double(
                  deliver: nil
                )
              )
            )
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
          expect(Registration.last.payment_transaction).to eq(nil)
        end
      end
    end
  end
end
