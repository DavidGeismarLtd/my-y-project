require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::DataMappings::GroupService do
  describe '.call' do
    let(:account) { create(:account, :three_sixty_learning) }
    let(:three_sixty_learning_group) { create(:three_sixty_learning_group, account:, lms_data: { name: 'Group name' }) }
    it 'returns a hash' do
      expect(described_class.call(learning_item: three_sixty_learning_group)).to eq({ yunoo_title: 'Group name' })
    end
  end
end
