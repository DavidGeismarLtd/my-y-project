require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::DataMappings::TrainingService, type: :service do
  describe "#call" do
    let(:account)   { create(:account, :moodle) }
    let!(:language) { create(:language, code: 'en') }
    let!(:skill)    { create(:skill, account: account, lms_id: 'some_skill_id') }
    let!(:category) { create(:category, account: account, lms_id: 'some_category_id') }

    context "without translations" do
      let(:rise_up_training) do
        create(:rise_up_training, account: account,
          lms_data: {
            "language"    => "en-US",
            "title"       => "Some training",
            "description" => "<p>Some description</p>",
            "objective"   => "<p>Some objective</p>",
            "eduduration" => 100,
            "skills"      => [],
            "categories"  => []
          }
        )
      end

      subject { described_class.new(learning_item: rise_up_training).call }

      it "returns translatable keys for the main language" do
        expect(subject).to eq({
          "yunoo_title_en" => "Some training",
          "description_en"   => "Some description",
          "goals_en"         => "Some objective",
          duration_in_minutes: 100,
          skill_ids: [],
          language_id: language.id,
          category_ids: []
        })
      end
    end

    context "with translations" do
      let(:rise_up_training) do
        create(:rise_up_training, account: account,
          lms_data: {
            "language"    => "en-US",
            "title"       => "Some training",
            "description" => "<p>Some description</p>",
            "objective"   => "<p>Some objective</p>",
            "eduduration" => 100,
            "skills"      => [skill.lms_id],
            "categories"  => [category.lms_id],
            "translations" => [
              {
                "language"    => "fr-FR",
                "title"       => "Formation en français",
                "description" => "<p>Description en français</p>",
                "objective"   => "<p>Objectif en français</p>"
              }
            ]
          }
        )
      end

      subject { described_class.new(learning_item: rise_up_training).call }

      it "includes main and translation keys using the proper locale suffix" do
        expect(subject).to include(
          "yunoo_title_en" => "Some training",
          "description_en"   => "Some description",
          "goals_en"         => "Some objective",
          "yunoo_title_fr"   => "Formation en français",
          "description_fr"   => "Description en français",
          "goals_fr"         => "Objectif en français"
        )
      end

      it "merges non-translatable fields correctly" do
        expect(subject).to include(
          duration_in_minutes: 100,
          language_id: language.id,
          skill_ids: [skill.id],
          category_ids: [category.id]
        )
      end
    end

    context "when HTML fields are nil" do
      let(:rise_up_training) do
        create(:rise_up_training, account: account,
          lms_data: {
            "language"    => "en-US",
            "title"       => "Training without description and objective",
            "description" => nil,
            "objective"   => nil,
            "eduduration" => 50,
            "skills"      => [],
            "categories"  => []
          }
        )
      end

      subject { described_class.new(learning_item: rise_up_training).call }

      it "sets description and goals to nil if HTML is not present" do
        expect(subject).to eq({
          "yunoo_title_en" => "Training without description and objective",
          "description_en"   => nil,
          "goals_en"         => nil,
          duration_in_minutes: 50,
          skill_ids: [],
          language_id: language.id,
          category_ids: []
        })
      end
    end
  end
end
