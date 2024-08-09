require 'rails_helper'

RSpec.describe LearningManagementSystems::Moodle::ClientService do
  describe '.call' do
    let(:account) { create(:account, :moodle) }
    let(:global_config) { create(:global_config, account:) }
    it 'sets up a new moodle client', :clean_db do
      expect(LearningManagementSystems::Moodle::ClientService.call(global_config:)).to be_a_kind_of(MoodleRb::Client)
    end
  end
end
