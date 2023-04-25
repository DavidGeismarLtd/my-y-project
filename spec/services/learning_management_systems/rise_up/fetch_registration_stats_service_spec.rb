require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::FetchRegistrationStatsService do
  let(:account) do
    create(:account, :rise_up, :with_global_config, name: 'the-account')
  end
  let(:user) do
    create(:user, account:, lms_id: 'the-user-id')
  end
  let(:registration) do
    create(:registration, account:, learning_item:, user:)
  end

  let(:subject) do
    described_class.call(registration:)
  end

  describe '.call' do
    before do
      allow_any_instance_of(RiseUp::Client).to receive(:retrieve_training_subscription).and_return(
        RiseUp::ApiResource::TrainingSubscription.new(
          score: 100,
          totaltime: 2500,
          progress: 200
        )
      )
      allow_any_instance_of(RiseUp::Client).to receive(:retrieve_training_subscriptions).and_return([
                                                                                                      RiseUp::ApiResource::TrainingSubscription.new(
                                                                                                        score: 100,
                                                                                                        totaltime: 2500,
                                                                                                        progress: 200
                                                                                                      )
                                                                                                    ])
    end
    context 'learning_item is a training' do
      let(:learning_item) do
        create(:rise_up_training, account:)
      end
      it 'returns the stats' do
        expect(subject).to eq(
          progress: 200,
          score: 100,
          total_time: 2500
        )
      end
    end
    context 'learning item is a group' do
      let(:learning_item) do
        create(:rise_up_group, account:)
      end
      it 'returns the stats' do
        expect(subject).to eq({})
      end
    end
    context 'learning item is a session_group' do
      let(:training) do
        create(:rise_up_training, account:)
      end
      let(:learning_item) do
        create(:rise_up_session_group, account:, training:)
      end
      it 'returns the stats' do
        expect(subject).to eq({
                                progress: 200,
                                score: 100,
                                total_time: 2500
                              })
      end
    end
  end
end
