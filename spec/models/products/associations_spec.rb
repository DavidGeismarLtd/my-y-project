require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'Associations' do
    let(:account) do
      create(:account, :with_default_language_fr, :with_default_currency_eur, lms_type: 'three_sixty_learning')
    end
    subject { create(:product, account:) }

    it { should have_many(:tickets).dependent(:nullify) }
    it { should have_many(:three_sixty_learning_products_path_sessions).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_path_sessions) }
    it { should have_many(:three_sixty_learning_products_sessions).dependent(:destroy) }
    it { should have_many(:three_sixty_learning_sessions) }
    it { should have_many(:rise_up_products_session_groups).dependent(:destroy) }
    it { should have_many(:invoice_items).dependent(:nullify) }
    it { should have_many(:frequently_asked_questions_products).dependent(:destroy) }
    it { should have_many(:frequently_asked_questions) }
    it { should have_many(:registrations).dependent(:nullify) }
    it { should have_many(:languages_products).dependent(:destroy) }
    it { should have_many(:products_skills).dependent(:destroy) }
    it { should have_many(:skills) }
    it { should have_many(:languages) }
    it { should have_many(:products_testimonials).dependent(:destroy) }
    it { should have_many(:organization_credits).dependent(:destroy) }
    it { should have_many(:testimonials) }
    it { should belong_to(:author).optional }
    it { should have_many(:recommendable_products_recommended_products) }
    it { should have_many(:recommended_products) }
  end
end
