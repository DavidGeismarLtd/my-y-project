require 'rails_helper'

RSpec.describe 'Product - Manual Slug Editing', type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en, :with_fr_language)
  end

  describe 'manual slug editing' do
    context 'when creating a product with a custom slug' do
      it 'uses the provided slug and normalizes it' do
        product = create(:product, account:, slug: 'My Custom Slug!')
        expect(product.slug).to eq('my-custom-slug')
      end
    end

    context 'when updating a product with a custom slug' do
      let(:product) { create(:product, account:, slug: 'original-slug') }

      it 'preserves the manually set slug when updating other attributes' do
        # Then manually set a custom slug
        product.update!(slug: 'my-custom-slug')
        expect(product.slug).to eq('my-custom-slug')

        # Update other attributes and ensure slug is preserved
        product.update!(yunoo_title: 'New Title')
        expect(product.slug).to eq('my-custom-slug')
      end
    end

    context 'when creating a product without a slug' do
      it 'allows blank slug for unpublished products' do
        product = create(:product, account:, slug: '', publication_status: { fr: false, en: false })
        expect(product.slug).to eq('')
        expect(product).to be_valid
      end
    end

    context 'slug normalization' do
      it 'normalizes slug with special characters' do
        product = create(:product, account:, slug: 'Test Product With Spaces & Special!')
        expect(product.slug).to eq('test-product-with-spaces-special')
      end

      it 'removes multiple consecutive hyphens' do
        product = create(:product, account:, slug: 'test---product')
        expect(product.slug).to eq('test-product')
      end

      it 'removes leading and trailing hyphens' do
        product = create(:product, account:, slug: '-test-product-')
        expect(product.slug).to eq('test-product')
      end
    end
  end

  describe 'slug validation for published products' do
    context 'when product is published in any locale' do
      it 'requires slug to be present' do
        product = build(:product, account:, slug: '', publication_status: { fr: true, en: false })
        expect(product).not_to be_valid
        expect(product.errors[:slug]).to include("can't be blank")
      end
    end

    context 'when product is not published in any locale' do
      it 'allows blank slug' do
        product = build(:product, account:, slug: '', publication_status: { fr: false, en: false })
        expect(product).to be_valid
      end
    end
  end

  describe 'slug uniqueness validation' do
    let!(:existing_product) { create(:product, account:, slug: 'duplicate-slug') }

    it 'prevents duplicate slugs within the same account' do
      duplicate_product = build(:product, account:, slug: 'duplicate-slug')
      expect(duplicate_product).not_to be_valid
      expect(duplicate_product.errors[:slug]).to include('has already been taken')
    end

    it 'allows duplicate slugs across different accounts' do
      other_account = create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en)
      duplicate_product = build(:product, account: other_account, slug: 'duplicate-slug')
      expect(duplicate_product).to be_valid
    end
  end

  describe 'slug format validation' do
    it 'rejects invalid characters' do
      product = build(:product, account:, slug: 'invalid@slug')
      expect(product).not_to be_valid
      expect(product.errors[:slug]).to include('must contain only lowercase letters, numbers, and hyphens')
    end

    it 'accepts valid slug format' do
      product = build(:product, account:, slug: 'valid-slug-123')
      expect(product).to be_valid
    end
  end
end
