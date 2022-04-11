require 'rails_helper'

RSpec.describe Product, type: :model do
  let(:account) { create(:account) }
  describe '#yunoo_title' do
    context 'the title is translatable' do
      let(:product) do
        create(:product, :with_program, account: account).tap do |product|
          product.yunoo_title_en = 'English name'
          product.yunoo_title_fr = 'French name'
          product.save!
        end
      end

      it 'returns the title in english with english locale' do
        I18n.with_locale(:en) do
          expect(product.yunoo_title).to eq('English name')
        end
      end

      it 'returns the title in english with english locale' do
        I18n.with_locale(:fr) do
          expect(product.yunoo_title).to eq('French name')
        end
      end
    end
  end
  describe 'translatable slugs' do
    let(:product) do
      create(:product, :with_program, account: account, yunoo_title_en: 'English name',
                                      yunoo_title_fr: 'French name')
    end

    describe 'slug generation on creation' do
      it 'generates slug on creation' do
        I18n.with_locale(:en) do
          expect(product.yunoo_title).to eq('English name')
        end

        I18n.with_locale(:fr) do
          expect(product.yunoo_title).to eq('French name')
        end

        I18n.with_locale(:en) do
          expect(product.slug).to eq('english-name')
        end

        I18n.with_locale(:fr) do
          product.save!
          expect(product.slug).to eq('french-name-1')
        end
      end
    end

    describe 'slug re-generation' do
      it 'should regenerate the slug when the title is updated' do
        I18n.with_locale(:en) do
          expect(product.slug).to eq('english-name')
          product.update!(yunoo_title_en: 'New english name')

          expect(product.slug).to eq('new-english-name-1')
        end

        I18n.with_locale(:fr) do
          product.save!
          expect(product.slug).to eq('french-name-1')
        end
      end
    end
  end
end
