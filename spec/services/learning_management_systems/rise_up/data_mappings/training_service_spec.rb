require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::DataMappings::TrainingService do
  describe '.call' do
    let(:account) { create(:account, :moodle) }
    let(:rise_up_training) do
      create(:rise_up_training, account:,
                                lms_data: { title: 'Some training', description: 'Some description', eduduration: 100, skills: [], categories: [] })
    end
    it 'returns a hash with base info', :clean_db do
      expect(described_class.call(learning_item: rise_up_training)).to eq({
                                                                            yunoo_title: 'Some training',
                                                                            description: 'Some description',
                                                                            skill_ids: [],
                                                                            language_id: nil,
                                                                            duration_in_minutes: 100,
                                                                            category_ids: []
                                                                          })
    end

    context 'when author is present' do
      let(:author) { create(:author, account:, email: 'random@author.com') }
      let(:rise_up_training) do
        create(:rise_up_training, account:,
                                  lms_data: { title: 'Some training', description: 'Some description', eduduration: 100, skills: [], categories: [] })
      end
      it 'returns a hash with author_id', :clean_db do
        expect(described_class.call(learning_item: rise_up_training)).to eq({
                                                                              yunoo_title: 'Some training',
                                                                              description: 'Some description',
                                                                              language_id: nil,
                                                                              duration_in_minutes: 100,
                                                                              skill_ids: [],
                                                                              category_ids: []
                                                                            })
      end
    end

    context 'when skills are present' do
      let(:skill) { create(:skill, account:, lms_id: 'some_skill_id') }
      let(:rise_up_training) do
        create(:rise_up_training, account:,
                                  lms_data: { title: 'Some training', description: 'Some description', eduduration: 100, skills: [skill.lms_id], categories: [] })
      end
      it 'returns a hash with skill_ids', :clean_db do
        expect(described_class.call(learning_item: rise_up_training)).to eq({
                                                                              yunoo_title: 'Some training',
                                                                              description: 'Some description',
                                                                              language_id: nil,
                                                                              skill_ids: [],
                                                                              duration_in_minutes: 100,
                                                                              skill_ids: [skill.id],
                                                                              category_ids: []
                                                                            })
      end
    end

    context 'when language is present' do
      let(:language) { create(:language, code: 'en') }
      let(:rise_up_training) do
        create(:rise_up_training, account:,
                                  lms_data: { title: 'Some training', description: 'Some description', eduduration: 100, language: language.code, skills: [], categories: [] })
      end
      it 'returns a hash with language_id', :clean_db do
        expect(described_class.call(learning_item: rise_up_training)).to eq({
                                                                              yunoo_title: 'Some training',
                                                                              description: 'Some description',
                                                                              duration_in_minutes: 100,
                                                                              skill_ids: [],
                                                                              language_id: language.id,
                                                                              category_ids: []
                                                                            })
      end
    end

    context 'when categories are present' do
      let(:category) { create(:category, account:, lms_id: 'some_category_id') }
      let(:rise_up_training) do
        create(:rise_up_training, account:,
                                  lms_data: { title: 'Some training', description: 'Some description', eduduration: 100, categories: [category.lms_id], skills: [] })
      end
      it 'returns a hash with category_ids', :clean_db do
        expect(described_class.call(learning_item: rise_up_training)).to eq({
                                                                              yunoo_title: 'Some training',
                                                                              description: 'Some description',
                                                                              skill_ids: [],
                                                                              language_id: nil,
                                                                              duration_in_minutes: 100,
                                                                              category_ids: [category.id]
                                                                            })
      end
    end
  end
end
