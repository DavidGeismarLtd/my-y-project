require 'rails_helper'

RSpec.describe 'Recommended Products Spec', type: :model do
  pending 'Marking all tests as pending'

  let!(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur,
      :with_default_language_fr,
      :with_en_language,
      subdomain: 'test-program'
    )
  end
  let(:recommended_products) do
    create_list(:product, 3, account:, publication_status: { fr: true, en: false })
  end
  let(:new_recommended_products) do
    create_list(:product, 3, account:, publication_status: { fr: true, en: true })
  end
  let(:product) do
    build(
      :product,
      account:
    )
  end

  context 'when product invalid' do
    context 'when no preexisting recommended products' do
      it 'should not save the associated recommended products' do
        product.recommended_product_ids = recommended_products.map(&:id)
        product.yunoo_title = nil
        product.publication_status = {
          fr: true,
          en: true
        }
        expect(product.save).to be_falsey
        expect(RecommendableProductsRecommendedProduct.all).to be_empty
      end
    end

    context 'when preexisting recommended products' do
      it 'should not save the new recommended products but not delete the old one either' do
        product.recommended_product_ids = recommended_products.map(&:id)
        product.publication_status = {
          fr: false,
          en: false
        }
        product.save
        product.yunoo_title = nil
        product.recommended_product_ids = new_recommended_products.map(&:id)
        product.publication_status = {
          fr: true,
          en: true
        }
        expect(product.save).to be_falsey
        expect(Product.find(product.id).recommended_product_ids).to match_array(recommended_products.map(&:id))
      end
    end
  end

  context 'when product valid' do
    context 'when no preexisting recommended products' do
      it 'should save the associated recommended products', skip: 'for now' do
        product.recommended_product_ids = recommended_products.map(&:id)
        product.publication_status = {
          fr: false,
          en: false
        }
        expect(product.save).to be_truthy
        expect(Product.find(product.id).recommended_products).to eq(recommended_products)
      end
    end

    context 'when preexisting recommended products' do
      it 'should save the new associated recommended product and delete the old ones' do
        product.recommended_product_ids = recommended_products.map(&:id)
        product.publication_status = {
          fr: false,
          en: false
        }
        product.save
        product.recommended_product_ids = new_recommended_products.map(&:id)
        expect(product.save).to be_truthy
        expect(Product.find(product.id).recommended_products.to_a).to match_array(new_recommended_products)
      end
    end
  end
end
