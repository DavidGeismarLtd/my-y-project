require 'rails_helper'
require_relative '../shared_context'

RSpec.describe LearningManagementSystems::RegisterLearnerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a moodle_course' do
      let(:learning_item) { create(:moodle_course, account:) }
      let(:lms_type) { 'moodle' }
      it 'creates a new registration' do
        subject
        expect(Registration.last.user.id).to eq(learner.id)
        expect(Registration.last.moodle_course.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction).to eq(nil)
      end

      context 'MoodleRb::MoodleError' do
        context 'program_session_finished' do
          before do
            allow_any_instance_of(Registration).to receive(:add_user_to_learning_item_on_lms).and_raise(
              MoodleRb::MoodleError, 'I am a moodle error'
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
                      failure_reason: 'I am a moodle error'
                    })
            expect { subject }.to raise_error(MoodleRb::MoodleError, 'I am a moodle error')
          end
        end
      end
    end
  end
end
