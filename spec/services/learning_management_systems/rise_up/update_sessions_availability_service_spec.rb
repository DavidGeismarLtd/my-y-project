require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::UpdateSessionsAvailabilityService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, lms_type: 'rise_up')
    end
    let(:rise_up_training) { create(:rise_up_training, :with_future_start_date_session_groups, account:) }
    let(:product) do
      create(:product, account:, learning_item: rise_up_training,
                       sessions_selection_mode: 'display_sessions_with_future_start_date')
    end

    let(:subject) do
      described_class.call(product.id)
    end

    it 'should call UpdateSeatsAvailabilityService 2 times with each sessions' do
      expect(LearningManagementSystems::RiseUp::UpdateSeatsAvailabilityService).to receive(:call).exactly(2).times
      subject
    end
  end
end
