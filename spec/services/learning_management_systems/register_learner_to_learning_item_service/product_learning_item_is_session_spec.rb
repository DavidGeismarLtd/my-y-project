require 'rails_helper'
require_relative 'shared_context'

RSpec.describe LearningManagementSystems::RegisterLearnerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a session' do
      let(:author) { create(:author, account:) }
      let(:program) { create(:program, author:, account:) }
      let(:learning_item) { create(:session, account:, program:) }
      context 'session has availabilities' do
        before do
          allow_any_instance_of(ThreeSixtyLearning::Session).to receive(:fully_booked_on_lms?).and_return(false)
        end
        it 'creates a new registration' do
          subject
          expect(Registration.last.user.id).to eq(learner.id)
          expect(Registration.last.session.id).to eq(learning_item.id)
          expect(Registration.last.payment_transaction).to eq(nil)
        end
      end

      context 'session is fully booked' do
        before do
          allow_any_instance_of(ThreeSixtyLearning::Session).to receive(:fully_booked_on_lms?).and_return(true)
          allow(Stripe::RefundProductService).to receive(:call).and_return(nil)
        end
        it 'calls Stripe RefundProductService' do
          expect(Stripe::RefundProductService).to receive(:call)
            .with({
                    product:,
                    learning_item:,
                    user: learner,
                    payment_transaction:
                  })
          subject
        end
      end

      context 'MoodleRb error' do
        it 'sends a failure mailer' do
          pending
        end
      end
      context 'Learning360::ApiResponseError' do
        context 'program_session_finished' do
          before do
            allow_any_instance_of(ThreeSixtyLearning::Session).to receive(:fully_booked_on_lms?).and_return(false)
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
              .with({
                      registration: an_instance_of(Registration),
                      failure_reason: 'program_session_finished'
                    })
            expect { subject }.to raise_error(Learning360::ApiResponseError, 'program_session_finished')
          end
        end
      end
    end
  end
end
