require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::ClientService do
  describe '.call' do
    let(:account) { create(:account, :rise_up) }
    let(:global_config) { create(:global_config, account:) }
    it 'sets up a new rise_up client' do
      expect(LearningManagementSystems::RiseUp::ClientService.call(global_config:)).to be_a_kind_of(RiseUp::Client)
    end
  end
end
