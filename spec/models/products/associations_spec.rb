require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'Associations' do
    it { should have_many(:tickets).dependent(:nullify) }
    it { should have_many(:products_path_sessions).dependent(:destroy) }
    it { should have_many(:path_sessions) }
    it { should have_many(:products_sessions).dependent(:destroy) }
    it { should have_many(:sessions) }
    it { should have_many(:invoice_items).dependent(:nullify) }
    it { should have_many(:frequently_asked_questions_products).dependent(:destroy) }
    it { should have_many(:frequently_asked_questions) }
    it { should have_many(:registrations).dependent(:nullify) }
    it { should have_many(:languages_products).dependent(:destroy) }
    it { should have_many(:languages) }
    it { should have_many(:products_testimonials).dependent(:destroy) }
    it { should have_many(:organization_credits).dependent(:destroy) }
    it { should have_many(:testimonials) }
    it { should have_one(:author) }
    it { should have_many(:program_learning_items_skills) }
    it { should have_many(:program_skills) }
    it { should have_many(:group_learning_items_skills) }
    it { should have_many(:group_skills) }
    it { should have_many(:recommendable_products_recommended_products) }
    it { should have_many(:recommended_products) }
  end
end
