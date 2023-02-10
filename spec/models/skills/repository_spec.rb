require 'rails_helper'

RSpec.describe 'Skill - SkillRepository', type: :model do
  let(:account) { create(:account, subdomain: 'my_random_subdomain') }
  let(:skill) { create(:skill, account:) }
  let(:program) { create(:program, account:) }
  let(:subject) { Skill.visible_in_published_products }
  let!(:product) do
    create(
      :product,
      publication_status:,
      learning_item: program,
      account:
    )
  end
  let!(:products_skill) do
    create(
      :products_skill,
      product:,
      skill:
    )
  end

  describe '.visible_in_published_products' do
    context 'in french' do
      before do
        I18n.locale = :fr
      end
      context 'with 1 draft product in french and 1 visible skill' do
        let(:skill_visibility) { true }
        let(:publication_status) { 'draft' }
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end
      context 'with 1 published product in french and 1 visible skill' do
        let(:skill_visibility) { true }
        let(:publication_status) { 'published' }
        it 'returns the visible skill' do
          expect(subject).to eq([skill])
        end
      end

      context 'with 1 published product in french and 1 non visible skill' do
        let(:skill_visibility) { false }
        let(:publication_status) { 'published' }
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end

      context 'with 1 draft product in french but published in en and 1 visible skill' do
        let(:skill_visibility) { true }
        let(:publication_status) { 'draft' }
        it 'does not return anything' do
          product.publication_status_fr = 'draft'
          product.publication_status_en = 'published'
          product.save!
          expect(subject).to be_empty
        end
      end
    end
  end
end
