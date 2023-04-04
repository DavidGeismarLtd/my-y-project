# frozen_string_literal: true

require_relative 'sync_360_service_context'
require 'rails_helper'
describe SyncLmsService do
  include_context 'sync_360_shared'
  context 'with too many remote program templates' do
    let(:lms_program_templates) do
      build_list(
        :lms_program_template,
        800
      )
    end
    before do
      setup_lms_calls_mocks
    end
    it 'raises an error' do
      expect do
        described_class.call(account.id)
      end.to raise_error(LearningManagementSystems::ThreeSixtyLearning::SyncService::ExceededProcessableRemoteProgramsLimit)
    end
  end

  context 'with too many remote skills' do
    let(:lms_skills) do
      build_list(
        :lms_skill,
        500
      )
    end
    before do
      setup_lms_calls_mocks
    end
    it 'raises an error' do
      expect do
        described_class.call(account.id)
      end.to raise_error(LearningManagementSystems::ThreeSixtyLearning::SyncService::ExceededProcessableRemoteSkillsLimit)
    end
  end
end
