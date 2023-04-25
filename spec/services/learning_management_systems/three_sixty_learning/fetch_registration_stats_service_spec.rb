require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::FetchRegistrationStatsService do
  let(:account) do
    create(:account, :three_sixty_learning, name: 'the-account')
  end

  describe '.call' do
    context 'session selection mode is automatic_next_earliest_future_start_date' do
    end
    context 'session selection mode is custom' do
    end
  end
end
