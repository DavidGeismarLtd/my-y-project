# frozen_string_literal: true

require 'rails_helper'
describe FilterProgramsService do
  let(:account) { create(:account) }
  let(:author) { create(:author, account: account) }
  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    create_list(:program, 3, :with_skills, :with_product, :published, account: account, author: author)
  end
  # create programs with different skills and available languages
  context 'search for a skill should render all programs with that skill' do
    it 'returns all programs with that skill' do
      filtered_programs = described_class.new({ skill_ids: [1] }).perform
      expect(
        filtered_programs.count
      ).to eq(1)
      expect(filtered_programs.first.skills.first.id).to eq(1)
    end
  end

  context 'search for two skills should render all programs with skill 1 or skill 2' do
    it 'returns all programs with skill 1 or 2' do
      filtered_programs = described_class.new({ skill_ids: [1, 2] }).perform
      expect(filtered_programs.count).to eq(2)
    end
  end

  context 'search for one skill and one language should render all programs with skill 1 and language 1' do
    before do
      p = Program.find(1)
      l = create(:language)
      create(
        :languages_program,
        language: l,
        program: p
      )
    end
    it 'returns programs with language and skill' do
      filtered_programs = described_class.new({ skill_ids: [1], language_ids: [1] }).perform
      expect(
        filtered_programs.count
      ).to eq(1)
    end
  end

  context 'search for two languages should render all languages available in language 1 or language 2' do
    before do
      create_list(:language, 2)
      create(
        :languages_program,
        language: Language.first,
        program: Program.first
      )
      create(
        :languages_program,
        language: Language.last,
        program: Program.last
      )
    end
    it 'returns correct programs' do
      pending('create language factory')
      filtered_programs = described_class.new({ language_ids: [1, 2] }).perform
      expect(
        filtered_programs.count
      ).to eq(2)
    end
  end
end
