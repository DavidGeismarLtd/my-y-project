require 'rails_helper'

RSpec.describe 'Product - ProductRepository', type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr,
           subdomain: 'my_random_subdomain')
  end
  let(:program) { create(:three_sixty_learning_program, account:) }
  let!(:product1) do
    create(
      :product,
      yunoo_title_fr: 'My product',
      short_description_fr: 'A great product',
      account:
    )
  end
  let!(:product2) do
    create(
      :product,
      account:,
      yunoo_title_fr: 'Another product', short_description_fr: 'A not so great product'
    )
  end
  let!(:product3) do
    create(
      :product,
      account:,
      yunoo_title_fr: 'My other product', short_description_fr: 'A really great product'
    )
  end
  describe '.search_by_yunoo_title_or_short_description' do
    context 'with one result matching by short_description' do
      before do
        I18n.locale = :fr
      end
      context 'full word match' do
        it 'returns the products ' do
          expect(Product.search_by_yunoo_title_or_short_description('great').uniq.count).to eq(3)
          # expect(Product.search_by_yunoo_title_or_short_description('great').uniq).to eq([product1, product2, product3])
        end
      end

      context 'partial word match' do
        it 'returns the matching products products ' do
          expect(Product.search_by_yunoo_title_or_short_description('gre').uniq.count).to eq(3)
          expect(Product.search_by_yunoo_title_or_short_description('gre').uniq.map(&:id)).to match_array([product1, product2,
                                                                                                           product3].map(&:id))
        end
      end

      context 'with another product matching in a different locale' do
        before do
          Mobility.with_locale(:en) do
            product1.yunoo_title = 'Mon produit'
            product1.short_description = 'Un grand produit'
            product1.save(validate: false)
          end

          Mobility.with_locale(:fr) do
            product2.yunoo_title = 'Un autre produit'
            product2.short_description = 'Un produit pas si grand'
            product2.save(validate: false)
          end
        end
        it 'should only return the product matching in the correct locale ' do
          expect(Product.search_by_yunoo_title_or_short_description('grand').uniq.count).to eq(1)
          expect(Product.search_by_yunoo_title_or_short_description('grand').uniq).to eq([product2])
        end
      end

      context 'with a product matching on a translated attribute other than yunoo_title or short_description' do
        before do
          Mobility.with_locale(:fr) do
            product3.short_description = 'Not matching'
            product3.description = 'A great product'
            product3.save(validate: false)
          end
        end
        it 'should only return the product matching in the correct locale ' do
          expect(Product.search_by_yunoo_title_or_short_description('great').uniq.count).to eq(2)
          expect(Product.search_by_yunoo_title_or_short_description('great').uniq.map(&:id)).to match_array([product1,
                                                                                                             product2].map(&:id))
        end
      end
    end
  end
end
