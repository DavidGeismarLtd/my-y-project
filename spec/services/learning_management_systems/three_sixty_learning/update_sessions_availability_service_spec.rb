require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::UpdateSessionsAvailabilityService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr,
             lms_type: 'three_sixty_learning')
    end
    let(:program) { create(:three_sixty_learning_program, :with_future_start_date_sessions, account:) }
    let(:product) do
      create(:product, account:, learning_item: program,
                       sessions_selection_mode: 'display_sessions_with_future_start_date')
    end

    let(:subject) do
      described_class.call(product.id)
    end

    it 'should call UpdateSeatsAvailabilityService n times with each sessions' do
      expect(LearningManagementSystems::ThreeSixtyLearning::UpdateSeatsAvailabilityService).to receive(:call).exactly(2).times
      subject
    end
  end
end
