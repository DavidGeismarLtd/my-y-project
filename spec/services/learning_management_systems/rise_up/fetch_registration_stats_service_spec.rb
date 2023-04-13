require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::FetchRegistrationStatsService do
  let(:account) do
    create(:account, :rise_up, name: 'the-account')
  end

  let(:subject) do
    described_class.call(registration:)
  end

  describe '.call' do
    context 'learning_item is a training' do
      let(:learning_item) do
        create(:rise_up_training, account:)
      end
      allow_any_instance_of(RiseUp::Client).to receive(:retrieve_training_subscription).and_return(
        RiseUp::ApiResource::TrainingSubscription.new(
          score: 100,
          totaltime: 2500,
          progress: 200
        )
      )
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
      let(:learning_item) do
        create(:rise_up_group, account:)
      end
      it 'returns the stats' do
        expect(subject).to eq({})
      end
    end
  end
end
