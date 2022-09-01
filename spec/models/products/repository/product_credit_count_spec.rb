require 'rails_helper'

RSpec.describe 'Product - ProductRepository', type: :model do
  let(:account) { create(:account) }
  let(:subject) { Product.product_credit_count(organization) }
  let(:organization) { create(:organization, account: account) }
  let(:product) do
    create(
      :product,
      account: account
    )
  end
  describe '.product_credit_count' do
    before do
      I18n.locale = :fr
    end
    context 'with 1 product published in the current locale' do
      context 'with no valid organization credit' do
        it 'does return the product as key and 0 as value' do
          product.publication_status_fr = 'published'
          product.save!
          expect(subject).to eq(
            { product => 0 }
          )
        end
      end

      context 'with 1 valid organization credit' do
        let!(:valid_organization_credit) do
          create(
            :organization_credit,
            organization: organization,
            account: account,
            product: product,
            status: 'valid'
          )
        end
        it 'does return the published product as key and 1 as value' do
          expect(subject).to eq(
            { product => 1 }
          )
        end
      end

      context 'with 1 valid organization credit and 1 used organization credit' do
        let!(:valid_organization_credit) do
          create(
            :organization_credit,
            organization: organization,
            account: account,
            product: product,
            status: 'valid'
          )
        end
        let!(:used_organization_credit) do
          create(
            :organization_credit,
            organization: organization,
            account: account,
            product: product,
            status: 'used'
          )
        end
        it 'does return the published product as key and 1 as value' do
          expect(subject).to eq(
            { product => 1 }
          )
        end
      end

      context 'with a product published in another locale' do
        let(:product_published_in_en) do
          create(
            :product,
            account: account
          )
        end

        it 'does return the published product as key and 1 as value' do
          product_published_in_en.publication_status_en = 'published'
          product_published_in_en.save!
          expect(subject).to eq(
            { product => 1 }
          )
        end
      end
    end
  end
end
