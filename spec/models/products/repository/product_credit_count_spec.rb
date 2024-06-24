require 'rails_helper'

RSpec.describe 'Product - ProductRepository', type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :with_en_language,
           lms_type:)
  end
  let(:subject) { Product.product_credit_count(organization) }
  let(:organization) { create(:organization, account:) }

  describe '.product_credit_count' do
    before do
      I18n.locale = :fr
    end
    context 'three_sixty_learning' do
      let(:product) do
        create(
          :product,
          :with_program_with_future_start_date_sessions,
          sessions_selection_mode: 'automatic_next_earliest_future_start_date',
          account:
        )
      end
      let(:lms_type) { 'three_sixty_learning' }
      context 'with 1 product published in the current locale (fr)' do
        before do
          product.publication_status = {
            fr: true,
            en: false
          }
          product.save!
          CatalogsProduct.create!(catalog: account.default_catalog, product:, account:)
        end
        context 'with no valid organization credit' do
          it 'does return the product' do
            expect(subject).to eq([product])
          end
          it 'returns the valid_credits_count for the product' do
            expect(subject.first.valid_credits_count).to eq(0)
          end
        end

        context 'with 1 valid organization credit' do
          let!(:valid_organization_credit) do
            create(
              :organization_credit,
              organization:,
              account:,
              product:,
              status: 'valid'
            )
          end
          it 'does return the product' do
            expect(subject).to eq([product])
          end
          it 'returns the valid_credits_count for the product' do
            expect(subject.first.valid_credits_count).to eq(1)
          end
        end

        context 'with 1 valid organization credit and 1 used organization credit' do
          let!(:valid_organization_credit) do
            create(
              :organization_credit,
              organization:,
              account:,
              product:,
              status: 'valid'
            )
          end

          let!(:used_organization_credit) do
            create(
              :organization_credit,
              organization:,
              account:,
              product:,
              status: 'used',
              subscription: nil
            )
          end

          it 'does return the product' do
            expect(subject).to eq([product])
          end
          it 'returns the valid_credits_count for the product' do
            expect(subject.first.valid_credits_count).to eq(1)
          end
        end

        context 'with a product published in another locale' do
          let(:product_published_in_en) do
            create(
              :product,
              account:
            )
          end
          before do
            product_published_in_en.publication_status = {
              en: true,
              fr: false
            }
            product_published_in_en.save!
          end
          it 'does not return the published product in the other locale' do
            expect(subject).to eq([product])
          end
        end
      end
    end

    context 'moodle' do
      let(:product) do
        create(
          :product,
          :with_moodle_course,
          account:
        )
      end
      let(:lms_type) { 'moodle' }
      context 'with 1 product published in the current locale' do
        before do
          product.publication_status = {
            fr: true,
            en: false
          }
          product.save!
          CatalogsProduct.create!(catalog: account.default_catalog, product:, account:)
        end
        context 'with no valid organization credit' do
          it 'does return the product' do
            expect(subject).to eq([product])
          end
          it 'returns the valid_credits_count for the product' do
            expect(subject.first.valid_credits_count).to eq(0)
          end
        end

        context 'with 1 valid organization credit' do
          let!(:valid_organization_credit) do
            create(
              :organization_credit,
              organization:,
              account:,
              product:,
              status: 'valid'
            )
          end
          it 'does return the product' do
            expect(subject).to eq([product])
          end
          it 'returns the valid_credits_count for the product' do
            expect(subject.first.valid_credits_count).to eq(1)
          end
        end

        context 'with 1 valid organization credit and 1 used organization credit' do
          let!(:valid_organization_credit) do
            create(
              :organization_credit,
              organization:,
              account:,
              product:,
              status: 'valid'
            )
          end

          let!(:used_organization_credit) do
            create(
              :organization_credit,
              organization:,
              account:,
              product:,
              status: 'used',
              subscription: nil
            )
          end

          it 'does return the product' do
            expect(subject).to eq([product])
          end
          it 'returns the valid_credits_count for the product' do
            expect(subject.first.valid_credits_count).to eq(1)
          end
        end

        context 'with a product published in another locale' do
          let(:product_published_in_en) do
            create(
              :product,
              account:
            )
          end
          before do
            product_published_in_en.publication_status = {
              en: true,
              fr: false
            }
            product_published_in_en.save!
          end
          it 'does not return the published product in the other locale' do
            expect(subject).to eq([product])
          end
        end
      end
    end
  end
end
