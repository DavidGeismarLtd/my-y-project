# frozen_string_literal: true

require 'rails_helper'
describe FilterProgramsService do
  let(:account) { create(:account, subdomain: 'my_random_subdomain') }
  let(:skill_one) { create(:skill, account: account, yunoo_name: 'skill_1') }
  let(:skill_two) { create(:skill, account: account, yunoo_name: 'skill_2') }
  let(:french_language) { create(:language, code: 'fr') }
  let(:english_language) { create(:language, code: 'en') }
  let(:skill_one_program) { create(:program, account: account) }
  let(:skill_two_program) { create(:program, account: account) }
  let(:french_program) { create(:program, account: account) }
  let(:english_program) { create(:program, account: account) }
  let(:skill_one_english_program) { create(:program, account: account) }

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    create(
      :programs_skill,
      account: account,
      program: skill_one_program,
      skill: skill_one
    )
    create(
      :programs_skill,
      account: account,
      program: skill_two_program,
      skill: skill_two
    )
    create(
      :programs_skill,
      account: account,
      program: skill_one_english_program,
      skill: skill_one
    )
    create(
      :languages_program,
      language: skill_one_english_program,
      program: english_program
    )
    create(
      :languages_program,
      language: french_language,
      program: french_program
    )
    create(
      :languages_program,
      language: english_language,
      program: english_program
    )
  end
  # create programs with different skills and available languages
  context 'search for a skill should render all programs with that skill' do
    it 'returns all programs with that skill' do
      skill = Skill.find_by_yunoo_name('skill_1')
      filtered_programs = described_class.new({ skill_ids: [skill.id] }).perform
      expect(
        filtered_programs.count
      ).to eq(1)
      expect(filtered_programs).to eq(1)
    end
  end

  context 'search for two skills should render all programs with skill 1 or skill 2' do
    it 'returns all programs with skill 1 or 2' do
      skill_1 = Skill.find_by_yunoo_name('skill_1')
      skill_2 = Skill.find_by_yunoo_name('skill_1')
      filtered_programs = described_class.new({ skill_ids: [skill_1.id, skill_2.id] }).perform
      expect(filtered_programs.count).to eq(2)
    end
  end

  context 'search for one skill and one language should render all programs with skill 1 and language 1' do
    it 'returns programs with language and skill' do
      skill_1 = Skill.find_by_yunoo_name('skill_1')
      english_language = Language.find_by_code('en')
      filtered_programs = described_class.new({ skill_ids: [skill_1.id], language_ids: [english_language.id] }).perform
      expect(
        filtered_programs.count
      ).to eq(1)
    end
  end

  context 'search for two languages should render all languages available in language 1 or language 2' do
    it 'returns correct programs' do
      french = Language.find_by_code('fr')
      english = Language.find_by_code('en')
      filtered_programs = described_class.new({ language_ids: [french.id, english.id] }).perform
      expect(
        filtered_programs.count
      ).to eq(3)
    end
  end
end
