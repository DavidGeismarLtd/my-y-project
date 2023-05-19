require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::DataMappings::GroupService do
  describe '.call' do
    let(:account) { create(:account, :rise_up) }
    let(:three_sixty_learning_group) { create(:three_sixty_learning_group, account:) }
    it 'returns a hash' do
      expect(described_class.call(three_sixty_learning_group)).to eq({})
    end
  end
end
