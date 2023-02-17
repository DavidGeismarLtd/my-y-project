require 'rails_helper'

RSpec.describe LearningManagementSystems::Moodle::CreateUserService do
  describe '.call' do
    context 'learning_item is a group' do
      let(:account) { create(:account, :moodle) }
      let(:global_config) { create(:global_config, account:) }
      it 'sets up a new moodle client' do
        expect(LearningManagementSystems::Moodle::ClientService.call(global_config)).to be_a_kind_of(MoodleRb)
      end
    end
  end
end
