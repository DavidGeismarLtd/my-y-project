require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::DataMappings::ProgramService do
  describe '.call' do
    let(:account) { create(:account, :three_sixty_learning, :with_default_currency_eur, :with_default_language_fr) }
    let(:program) do
      create(:three_sixty_learning_program, account:,
                                            lms_data: { name: 'Program 1', description: 'some program', skills: [] })
    end
    it 'without author, skills, or language ids' do
      expect(described_class.call(learning_item: program)).to eq({
                                                                   yunoo_title: 'Program 1',
                                                                   description: 'some program',
                                                                   short_description: 'some program',
                                                                   author_id: nil,
                                                                   skill_ids: []
                                                                 })
    end

    context 'with author' do
      let!(:author) { create(:author, account:, email: 'author@email.com') }
      let(:program) do
        create(:three_sixty_learning_program, account:,
                                              lms_data: { name: 'Program 1', desription: 'some program', author: author.email, skills: [] })
      end
      it 'returns the author id' do
        expect(described_class.call(learning_item: program)[:author_id]).to eq(author.id)
      end
    end

    context 'with a skill' do
      let!(:skill) { create(:skill, account:, lms_id: '1234') }
      let(:program) do
        create(:three_sixty_learning_program, account:,
                                              lms_data: { name: 'Program 1', desription: 'some program', skills: ['1234'] })
      end

      it 'returns the skill id' do
        expect(described_class.call(learning_item: program)[:skill_ids]).to eq([skill.id])
      end
    end
  end
end
