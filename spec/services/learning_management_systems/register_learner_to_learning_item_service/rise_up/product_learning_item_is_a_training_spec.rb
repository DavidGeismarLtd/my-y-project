require 'rails_helper'
require_relative '../shared_context'

RSpec.describe LearningManagementSystems::RegisterLearnerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a rise_up_training' do
      let(:learning_item) { create(:rise_up_training, account:) }
      let(:lms_type) { 'rise_up' }
      it 'creates a new registration' do
        subject
        expect(Registration.last.user.id).to eq(learner.id)
        expect(Registration.last.rise_up_training.id).to eq(learning_item.id)
        expect(Registration.last.payment_transaction).to eq(nil)
        expect(Registration.last.lms_data).to include({ 'id' => 'random_id' })
        expect(Registration.last.lms_id).to eq('random_id')
      end

      context 'RiseUp::ApiResponseError' do
        before do
          allow_any_instance_of(Registration).to receive(:add_user_to_learning_item_on_lms).and_raise(
            RiseUp::ApiResponseError, 'I am a rise_up error'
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
                    failure_reason: 'I am a rise_up error'
                  })
          expect { subject }.to raise_error(RiseUp::ApiResponseError, 'I am a rise_up error')
        end
      end
    end
  end
end
