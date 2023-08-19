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

    it 'creates the programs' do
      expect(ThreeSixtyLearning::Program.first.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end

    it 'creates the learning paths' do
      expect(ThreeSixtyLearning::Path.count).to eq(1)
      expect(ThreeSixtyLearning::Path.first.lms_data['_id']).to eq '62a9708e88e49fd38d8d099b'
    end

    it 'creates learning paths steps' do
      expect(ThreeSixtyLearning::Step.count).to eq(4)
      expect(ThreeSixtyLearning::Step.first.path_id).to eq ThreeSixtyLearning::Path.first.id
    end

    it 'creates courses' do
      expect(ThreeSixtyLearning::Course.count).to eq(1)
      expect(ThreeSixtyLearning::Course.first.lms_data['_id']).to eq '603d7574f9b3a76aaf11f174'
    end

    it 'should initialize course translatable attributes in both english and french' do
      course = ThreeSixtyLearning::Course.first
      expect(course.yunoo_title_fr).to eq 'Comment créer des formations de qualité sur le web'
      expect(course.yunoo_title_en).to eq 'Comment créer des formations de qualité sur le web'
      expect(course.description_fr).to eq 'Some description'
      expect(course.description_en).to eq 'Some description'
    end

    it 'creates a skill' do
      skill = Skill.first
      expect(skill.lms_data['_id']).to eq '6047c9748dc7dd38d09799f7'
    end

    it 'should initialize skill translatable attributes in both english and french' do
      skill = Skill.first
      expect(skill.yunoo_name_fr).to eq 'programmation'
      expect(skill.yunoo_name_en).to eq 'programmation'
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
  end
end
