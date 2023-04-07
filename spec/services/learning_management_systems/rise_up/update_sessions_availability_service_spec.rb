require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::UpdateSessionsAvailabilityService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, lms_type: 'rise_up') }
    let(:rise_up_training) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
    let(:product) { create(:product, account:, sessions_selection_mode: 'display_sessions_with_future_start_date') }

    let(:subject) do
      described_class.call(product.id)
    end

    it 'should call UpdateSeatsAvailabilityService 2 times with each sessions' do
      expect(LearningManagementSystems::RiseUp::UpdateSeatsAvailabilityService).to receive(:call).exactly(2).times
      subject
    end
  end
end
