# frozen_string_literal: true

require_relative 'sync_service_context'
require 'rails_helper'
describe SyncLmsService do
  include_context 'sync_rise_up_shared'
  context 'resources dont exist' do
    before do
      setup_lms_calls_mocks
      described_class.call(account.id)
    end

    it 'creates the trainings' do
      expect(RiseUp::Training.first.lms_data['id']).to eq 570_833
    end

    it 'creates modules' do
      expect(RiseUp::Module.first.lms_data['id']).to eq 668_944
    end

    it 'creates a skill' do
      expect(Skill.first.lms_data['id']).to eq 12
    end

    # it 'associates a skill to a learning item' do
    # end

    it 'associates modules to trainings' do
    end

    # it 'creates an author' do
    #   expect(Author.first.email).to eq 'test_author@gmail.com'
    # end

    it 'creates the groups' do
      expect(RiseUp::Group.first.lms_data['id']).to eq 22
    end
  end
end
