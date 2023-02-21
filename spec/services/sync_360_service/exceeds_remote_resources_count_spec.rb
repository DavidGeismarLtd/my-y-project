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
      expect { described_class.call(account.id) }.to raise_error(Lms::Resources::ExceededProcessableRemoteProgramsLimit)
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
      expect { described_class.call(account.id) }.to raise_error(Lms::Resources::ExceededProcessableRemoteSkillsLimit)
    end
  end
end
