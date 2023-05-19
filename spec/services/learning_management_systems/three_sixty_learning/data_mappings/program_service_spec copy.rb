RSpec.describe LearningManagementSystems::ThreeSixtyLearning::DataMappings::PathService do
  describe '.call' do
    let(:account) { create(:account, :moodle) }
    let(:path) { create(:path, account:) }
    it 'returns a hash' do
      expect(described_class.call(path)).to eq({})
    end
  end
end
