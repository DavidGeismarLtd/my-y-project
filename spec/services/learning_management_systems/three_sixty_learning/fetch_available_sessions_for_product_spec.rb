require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::FetchAvailableSessionsForProduct do
  let(:account) do
    create(:account, :rise_up, name: 'the-account')
  end

  describe '.call' do
    context 'session selection mode is automatic_next_earliest_future_start_date' do
      # TODO: writte test !!
    end
    context 'session selection mode is custom' do
      # TODO: writte test !!
    end
  end
end
