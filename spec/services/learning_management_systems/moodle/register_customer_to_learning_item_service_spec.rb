require 'rails_helper'

RSpec.describe LearningManagementSystems::Moodle::RegisterCustomerToLearningItemService do
  describe '.call' do
    context 'on success' do
      let(:account) { create(:account, :moodle) }
      let(:global_config) { create(:global_config, account:) }
      it 'updates the user' do
        expect(LearningManagementSystems::Moodle::ClientService.call(global_config)).to be_a_kind_of(MoodleRb)
      end
    end
  end
end
