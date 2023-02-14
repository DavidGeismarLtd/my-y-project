# frozen_string_literal: true

require_relative 'sync_360_service_context'
require 'rails_helper'
describe Sync360Service do
  include_context 'sync_360_shared'
  context 'resources dont exist' do
    before do
      setup_lms_calls_mocks
      described_class.call(account.id)
    end

    it 'creates the programs' do
      expect(ThreeSixtyLearning::Program.first.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end

    it 'creates courses' do
    end

    it 'creates a skill' do
    end

    it 'associates a skill to a learning item' do
    end

    it 'associates courses to programs' do
    end

    it 'creates an author' do
      expect(Author.first.email).to eq 'test_author@gmail.com'
    end

    it 'creates the groups' do
      expect(ThreeSixtyLearning::Group.first.lms_data['_id']).to eq '5f760c123b0aa8974e155335'
    end

    it 'associates the group with the right Program' do
      pending 'not sure this logic is still implemented'
      group_program = ThreeSixtyLearning::Group.first.program
      expect(group_program.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end
  end
end
