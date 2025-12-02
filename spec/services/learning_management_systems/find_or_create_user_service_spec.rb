# spec/services/learning_management_systems/find_or_create_user_service_spec.rb
require 'rails_helper'

RSpec.describe LearningManagementSystems::FindOrCreateUserService, type: :service do
  let(:user) { create(:user, account:) }
  let(:groups) { %w[group1 group2] }
  let(:locale) { 'en' }
  let(:service) { described_class.new(user:, groups:, locale:) }

  describe '#call' do
    context 'when lms_type is moodle' do
      let(:account) { create(:account, lms_type: 'moodle') }

      it 'calls the Moodle FindOrCreateUserService' do
        expect(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).with(user:)
        service.call
      end
    end

    context 'when lms_type is three_sixty_learning' do
      let(:account) { create(:account, lms_type: 'three_sixty_learning') }

      it 'calls the ThreeSixtyLearning FindOrCreateUserService with groups and locale' do
        expect(LearningManagementSystems::ThreeSixtyLearning::FindOrCreateUserService).to receive(:call).with(
          user:, groups:, locale:
        )
        service.call
      end
    end

    context 'when lms_type is rise_up' do
      let(:account) { create(:account, lms_type: 'rise_up') }
      let(:user_activation_date) { nil }

      it 'calls the RiseUp FindOrCreateUserService with groups' do
        expect(LearningManagementSystems::RiseUp::FindOrCreateUserService).to receive(:call).with(user:,
                                                                                                  groups:, user_activation_date:)
        service.call
      end
    end

    context 'when an LMS API error occurs' do
      let(:account) { create(:account, lms_type: 'moodle') }
      let(:error_message) { 'API Error' }

      before do
        allow(LearningManagementSystems::Moodle::FindOrCreateUserService).to receive(:call).and_raise(
          ::MoodleRb::MoodleError, error_message
        )
        allow(Sentry).to receive(:capture_exception)
        allow(LearningManagementSystems::UserCreationFailureMailer).to receive_message_chain(:with, :recap, :deliver)
      end

      it 'captures the exception with Sentry' do
        expect(Sentry).to receive(:capture_exception).with(instance_of(::MoodleRb::MoodleError))
        expect { service.call }.to raise_error(::MoodleRb::MoodleError)
      end

      it 'sends a user creation failure email' do
        expect(LearningManagementSystems::UserCreationFailureMailer).to receive_message_chain(:with, :recap, :deliver)
        expect { service.call }.to raise_error(::MoodleRb::MoodleError)
      end
    end
  end

  describe '#send_user_creation_failure_email' do
    let(:account) { create(:account, lms_type: 'moodle') }
    let(:error) { ::MoodleRb::MoodleError.new('Failed to create user') }

    it 'sends a failure recap email' do
      mailer = double('mailer')
      expect(LearningManagementSystems::UserCreationFailureMailer).to receive(:with).with(user:,
                                                                                          failure_reason: error.message).and_return(mailer)
      expect(mailer).to receive_message_chain(:recap, :deliver)
      service.send(:send_user_creation_failure_email, error)
    end
  end

  describe '#rescued_lms_api_errors' do
    let(:account) { create(:account, lms_type: 'moodle') }
    it 'returns the correct array of LMS API errors' do
      expect(service.send(:rescued_lms_api_errors)).to match_array([::Learning360::ApiResponseError,
                                                                    ::MoodleRb::MoodleError, ::RiseUp::ApiResponseError])
    end
  end
end
