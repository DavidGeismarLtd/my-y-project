require 'rails_helper'

RSpec.describe ::LearningManagementSystems::ThreeSixtyLearning::DataMappings::PathService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :moodle)
    end
    let(:path) do
      create(:three_sixty_learning_path, account:,
                                         lms_data: { name: 'Path 1', description: 'some path', skillIds: [], translationsLangs: [] })
    end
    it 'without author, skills, or language ids' do
      expect(described_class.call(learning_item: path)).to eq({
                                                                yunoo_title: 'Path 1',
                                                                description: 'some path',
                                                                language_id: nil,
                                                                skill_ids: [],
                                                                available_language_ids: []
                                                              })
    end

    context 'with a skill' do
      let!(:skill) { create(:skill, account:, lms_id: '1234') }
      let(:program) do
        create(:three_sixty_learning_program, account:,
                                              lms_data: { name: 'Path 1', desription: 'some program', skillIds: ['1234'], translationsLangs: [] })
      end

      it 'returns the skill id' do
        expect(described_class.call(learning_item: program)[:skill_ids]).to eq([skill.id])
      end
    end

    context 'with translationLangs' do
      let!(:language) { create(:language, code: 'fr') }
      let(:path) do
        create(:three_sixty_learning_path, account:,
                                           lms_data: { name: 'Path 1', desription: 'some program', translationsLangs: ['fr'], skillIds: [] })
      end

      it 'returns the language id' do
        expect(described_class.call(learning_item: path)[:available_language_ids]).to eq([language.id])
      end
    end
  end
end
