require 'rails_helper'

RSpec.describe 'Product - Slug Management', type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en, :with_fr_language)
  end

  describe 'no automatic slug generation' do
    context 'when creating a product with a title but no slug' do
      it 'does not automatically generate a slug' do
        product = create(:product, account:, yunoo_title: 'My Awesome Product', slug: nil, publication_status: { fr: false, en: false })
        expect(product.slug).to be_blank
      end
    end

    context 'when creating a product without a title and no slug' do
      it 'does not generate any slug' do
        product = create(:product, account:, yunoo_title: '', slug: nil, publication_status: { fr: false, en: false })
        expect(product.slug).to be_blank
      end
    end
  end

  describe 'manual slug editing' do
    context 'when creating a product with a custom slug' do
      it 'uses the provided slug and normalizes it' do
        product = create(:product, account:, slug: 'My Custom Slug!', publication_status: { fr: false, en: false })
        expect(product.slug).to eq('my-custom-slug')
      end
    end

    context 'when updating a product with a custom slug' do
      let(:product) { create(:product, account:, yunoo_title: 'Original Title', slug: 'original-slug', publication_status: { fr: false, en: false }) }

      it 'preserves the manually set slug when updating other attributes' do
        # Manually set a custom slug
        product.update!(slug: 'my-custom-slug')
        expect(product.slug).to eq('my-custom-slug')

        # Update other attributes and ensure slug is preserved
        product.update!(yunoo_title: 'New Title')
        expect(product.slug).to eq('my-custom-slug')
      end
    end

    context 'slug normalization' do
      it 'normalizes slug with special characters' do
        product = create(:product, account:, slug: 'Test Product With Spaces & Special!', publication_status: { fr: false, en: false })
        expect(product.slug).to eq('test-product-with-spaces-special')
      end

      it 'removes multiple consecutive hyphens' do
        product = create(:product, account:, slug: 'test---product', publication_status: { fr: false, en: false })
        expect(product.slug).to eq('test-product')
      end

      it 'removes leading and trailing hyphens' do
        product = create(:product, account:, slug: '-test-product-', publication_status: { fr: false, en: false })
        expect(product.slug).to eq('test-product')
      end
    end
  end

  describe 'slug validation for published products' do
    context 'when product is published in any locale' do
      it 'requires slug to be present' do
        product = build(:product, account:, slug: '', publication_status: { fr: true, en: false })
        expect(product).not_to be_valid
        expect(product.errors[:slug]).to include("doit être rempli(e)")
      end

      it 'requires slug to be present when published in multiple locales' do
        product = build(:product, account:, slug: nil, publication_status: { fr: true, en: true })
        expect(product).not_to be_valid
        expect(product.errors[:slug]).to include("doit être rempli(e)")
      end
    end

    context 'when product is not published in any locale' do
      it 'allows blank slug' do
        product = build(:product, account:, slug: '', publication_status: { fr: false, en: false })
        expect(product).to be_valid
      end

      it 'allows nil slug' do
        product = build(:product, account:, slug: nil, publication_status: { fr: false, en: false })
        expect(product).to be_valid
      end
    end
  end

  describe 'slug uniqueness validation' do
    let!(:existing_product) { create(:product, account:, slug: 'duplicate-slug', publication_status: { fr: false, en: false }) }

    it 'prevents duplicate slugs within the same account' do
      duplicate_product = build(:product, account:, slug: 'duplicate-slug', publication_status: { fr: false, en: false })
      expect(duplicate_product).not_to be_valid
      expect(duplicate_product.errors[:slug]).to include('est déjà utilisé(e)')
    end
  end

  describe 'slug format validation and normalization' do
    it 'normalizes invalid characters to valid format' do
      product = build(:product, account:, slug: 'invalid@slug', publication_status: { fr: false, en: false })
      expect(product).to be_valid
      expect(product.slug).to eq('invalid-slug')
    end

    it 'accepts valid slug format' do
      product = build(:product, account:, slug: 'valid-slug-123', publication_status: { fr: false, en: false })
      expect(product).to be_valid
      expect(product.slug).to eq('valid-slug-123')
    end

    it 'normalizes uppercase characters to lowercase' do
      product = build(:product, account:, slug: 'Invalid-Slug', publication_status: { fr: false, en: false })
      expect(product).to be_valid
      expect(product.slug).to eq('invalid-slug')
    end

    it 'normalizes spaces to hyphens' do
      product = build(:product, account:, slug: 'invalid slug', publication_status: { fr: false, en: false })
      expect(product).to be_valid
      expect(product.slug).to eq('invalid-slug')
    end

    it 'rejects slug that becomes empty after normalization' do
      product = build(:product, account:, slug: '@@@', publication_status: { fr: true, en: false })
      expect(product).not_to be_valid
      expect(product.errors[:slug]).to include('doit être rempli(e)')
    end
  end
end
