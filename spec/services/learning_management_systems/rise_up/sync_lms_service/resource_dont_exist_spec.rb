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

    it 'creates the trainings', :clean_db do
      expect(RiseUp::Training.first.lms_data['id']).to eq 570_833
    end

    it 'creates modules', :clean_db do
      expect(RiseUp::Module.first.lms_data['id']).to eq 668_944
    end

    it 'should initialize modules translatable attributes in both english and french', :clean_db do
      mod = RiseUp::Module.first
      expect(mod.yunoo_title_fr).to eq 'Introduction à Rise Up Academy'
      expect(mod.yunoo_title_en).to eq 'Introduction à Rise Up Academy'
      expect(mod.description_fr).to eq 'some crazy description'
      expect(mod.description_en).to eq 'some crazy description'
      expect(mod.account).to eq account
    end

    it 'creates a skill', :clean_db do
      expect(Skill.first.lms_data['id']).to eq 12
      expect(Skill.first.account).to eq account
    end

    it 'should initialize skill translatable attributes in both english and french', :clean_db do
      skill = Skill.first
      expect(skill.yunoo_name_fr).to eq 'skill 2'
      expect(skill.yunoo_name_en).to eq 'skill 2'
    end

    it 'should create a category', :clean_db do
      expect(Category.first.lms_data['id']).to eq 39_810
      expect(Category.first.lms_source).to eq('rise_up')
      expect(Category.first.account).to eq account
    end

    it 'should initialize category translatable attributes in both english and french', :clean_db do
      category = Category.first
      expect(category.name_fr).to eq 'Gestion de la plateforme'
      expect(category.name_en).to eq 'Gestion de la plateforme'
    end

    # it 'associates a skill to a learning item' do
    # end

    it 'associates modules to trainings' do
    end

    # it 'creates an author' do
    #   expect(Author.first.email).to eq 'test_author@gmail.com'
    # end

    it 'creates the groups', :clean_db do
      expect(RiseUp::Group.first.lms_data['id']).to eq 22
      expect(RiseUp::Group.first.account).to eq account
    end
  end
end
