# frozen_string_literal: true

require 'rails_helper'
describe FilterProductsService do
  let(:account) { create(:account, subdomain: 'my_random_subdomain') }
  let(:skill_one) { create(:skill, account:) }
  let(:skill_two) { create(:skill, account:) }
  let(:lang_one) { create(:language) }
  let(:lang_two) { create(:language) }
  let(:french_program) { create(:three_sixty_learning_program, :published, account:) }
  let(:english_program) { create(:three_sixty_learning_program, :published, account:) }
  let(:skill_one_english_program) { create(:three_sixty_learning_program, :published, account:) }
  let(:skill_one_program) { create(:three_sixty_learning_program, :published, account:) }
  let(:skill_two_program) { create(:three_sixty_learning_program, :published, account:) }

  before(:each) do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    create(:programs_skill, account:, program: skill_one_program, skill: skill_one)
    create(:programs_skill, account:, program: skill_two_program, skill: skill_two)
    create(:programs_skill, account:, program: skill_one_english_program, skill: skill_one)
    create(:languages_program, language: lang_two, program: skill_one_english_program)
    create(:languages_program, language: lang_one, program: french_program)
    create(:languages_program, language: lang_two, program: english_program)
  end
  # create programs with different skills and available languages
  context 'search for a skill should render all programs with that skill' do
    it 'returns all visible programs with that skill' do
      expect(described_class.new({ skill_ids: [skill_one.id] }).perform)
        .to have_attributes(size: 2)
        .and(include(skill_one_program, skill_one_english_program))
    end
  end

  context 'search for two skills should render all programs with skill 1 or skill 2' do
    it 'returns all programs with skill 1 or 2' do
      filtered_programs = described_class.new({ skill_ids: [skill_one.id, skill_two.id] }).perform
      expect(filtered_programs.count).to eq(2)
    end
  end

  context 'search for one skill and one language should render all programs with skill 1 and language 1' do
    it 'returns programs with language and skill' do
      filtered_programs = described_class.new(
        { skill_ids: [skill_one.id], language_ids: [lang_two.id] }
      ).perform
      expect(
        filtered_programs.count
      ).to eq(1)
    end
  end

  context 'search for two languages should render all languages available in language 1 or language 2' do
    it 'returns correct programs' do
      filtered_programs = described_class.new({ language_ids: [lang_one.id, lang_two.id] }).perform
      expect(
        filtered_programs.count
      ).to eq(3)
    end
  end
end
