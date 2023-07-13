require 'rails_helper'

RSpec.describe 'Skill - SkillRepository', type: :model do
  let(:account) do
    create(:account, :with_default_language_fr, :with_en_language, :with_default_currency_eur,
           subdomain: 'my_random_subdomain')
  end
  let(:skill) { create(:skill, account:) }
  let(:subject) { Skill.visible_in_published_products }
  let!(:product) do
    create(
      :product,
      publication_status:,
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
        let(:publication_status) do
          {
            fr: false,
            en: false
          }
        end
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end
      context 'with 1 published product in french and 1 visible skill' do
        let(:publication_status) do
          {
            fr: true,
            en: false
          }
        end
        it 'returns the visible skill' do
          expect(subject).to eq([skill])
        end
      end

      context 'with 1 draft product in french but published in en' do
        let(:publication_status) { 'draft' }
        it 'does not return anything' do
          product.publication_status = {
            'en' => true,
            'fr' => false
          }
          product.save!
          expect(subject).to be_empty
        end
      end
    end
  end
end
