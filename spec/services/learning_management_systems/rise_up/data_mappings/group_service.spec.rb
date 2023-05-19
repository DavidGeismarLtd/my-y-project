require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::DataMappings::GroupService do
  describe '.call' do
    let(:account) { create(:account, :rise_up) }
    let(:rise_up_group) { create(:rise_up_group, account:, lms_data: { name: 'Some group name' }) }
    it 'returns a hash' do
      expect(described_class.call(learning_item: rise_up_group)).to eq({
                                                                         yunoo_title: 'Some group name'
                                                                       })
    end
  end
end
