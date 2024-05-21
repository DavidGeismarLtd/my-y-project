# frozen_string_literal: true

require_relative 'sync_360_service_context'
require 'rails_helper'
describe SyncLmsService do
  include_context 'sync_360_shared'
  context 'resources dont exist' do
    before do
      setup_lms_calls_mocks
      described_class.call(account.id)
    end

    it 'calls UpsertResourceJob' do
      # expect 8 calls to UpsertResourceJob
      expect(::ThreeSixtyLearning::UpsertResourceJob).to have_received(:perform_later).exactly(8).times
    end
  end
end
