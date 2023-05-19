require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::DataMappings::GroupService do
  describe '.call' do
    let(:account) { create(:account, :rise_up) }
    let(:rise_up_group) { create(:rise_up_group, account:) }
    it 'returns a hash' do
      expect(described_class.call(rise_up_group)).to eq({})
    end
  end
end
