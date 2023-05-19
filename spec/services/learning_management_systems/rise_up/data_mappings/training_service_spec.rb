require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::DataMappings::TrainingService do
  describe '.call' do
    let(:account) { create(:account, :moodle) }
    let(:rise_up_training) { create(:rise_up_training, account:) }
    it 'returns a hash' do
      expect(described_class.call(rise_up_training)).to eq({})
    end
  end
end
