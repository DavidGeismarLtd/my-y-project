require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::ClientService do
  describe '.call' do
    let(:account) { create(:account, :three_sixty_learning) }
    let(:global_config) { create(:global_config, account:) }
    it 'sets up a new three_sixty_learning client' do
      expect(LearningManagementSystems::ThreeSixtyLearning::ClientService.call(global_config:)).to be_a_kind_of(Learning360::Client)
    end
  end
end
