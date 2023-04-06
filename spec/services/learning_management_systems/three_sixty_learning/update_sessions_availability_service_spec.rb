require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::UpdateSessionsAvailabilityService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, lms_type: 'three_sixty_learning') }

    let(:subject) do
      described_class.call(account:, product:)
    end

    it 'should call UpdateSeatsAvailabilityService n times with each sessions' do
      expect(UpdateSeatsAvailabilityService).to receive(:call).exactly(3).times
    end
  end
end
