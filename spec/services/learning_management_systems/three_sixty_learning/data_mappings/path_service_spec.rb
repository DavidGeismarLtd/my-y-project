RSpec.describe LearningManagementSystems::ThreeSixtyLearning::DataMappings::ProgramService do
  describe '.call' do
    let(:account) { create(:account, :moodle) }
    let(:program) { create(:program, account:) }
    it 'returns a hash' do
      expect(described_class.call(program)).to eq({})
    end
  end
end
