# == Schema Information
#
# Table name: products
#
#  id                                         :bigint           not null, primary key
#  acquisition_mode                           :string           default("payment")
#  activation_date                            :datetime
#  allow_online_payment                       :boolean          default(FALSE), not null
#  allow_registration_on_rise_up_waiting_list :boolean          default(FALSE), not null
#  allow_registration_request                 :boolean          default(FALSE), not null
#  allow_registration_to_rise_up_waiting_list :boolean          default(FALSE), not null
#  cpf_training_url                           :string
#  default_price_with_tax_cents               :integer          default(0)
#  default_price_without_tax_cents            :integer          default(0)
#  display_image                              :boolean          default(TRUE), not null
#  display_price_kind                         :string           default("price_without_tax")
#  display_price_with_tax                     :boolean          default(FALSE)
#  display_price_without_tax                  :boolean          default(FALSE)
#  duration_in_minutes                        :integer          default(0)
#  funding                                    :string
#  invoice_request                            :boolean          default(FALSE)
#  is_published                               :boolean          default(FALSE), not null
#  learning_item_type                         :string
#  payment_mode                               :string           default("test")
#  paystack_product_description               :string
#  paystack_product_name                      :string
#  position                                   :integer
#  price_cents_currencies                     :jsonb
#  price_recurring_interval                   :string
#  price_tiers                                :jsonb
#  product_access_period_in_days              :integer
#  publication_status                         :jsonb
#  quote_request                              :boolean          default(FALSE), not null
#  ranking_percentage                         :integer
#  redirect_to_contact_form_for_registration  :boolean          default(FALSE), not null
#  sessions_selection_mode                    :string
#  show_learning_item_content                 :boolean          default(TRUE), not null
#  show_price_details                         :boolean          default(TRUE), not null
#  slug                                       :string
#  stripe_product_description                 :string
#  stripe_product_name                        :string
#  created_at                                 :datetime         not null
#  updated_at                                 :datetime         not null
#  account_id                                 :bigint           not null
#  author_id                                  :bigint
#  learning_item_id                           :integer
#  paystack_live_plan_id                      :string
#  paystack_live_product_id                   :string
#  paystack_test_plan_id                      :string
#  paystack_test_product_id                   :string
#  stripe_live_price_id                       :string
#  stripe_live_product_id                     :string
#  stripe_test_price_id                       :string
#  stripe_test_product_id                     :string
#
# Indexes
#
#  index_products_on_account_id           (account_id)
#  index_products_on_author_id            (author_id)
#  index_products_on_slug_and_account_id  (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (author_id => authors.id)
#
require 'rails_helper'

RSpec.describe Product, type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :with_en_language)
  end

  describe 'validations' do
    context 'product_access_period_in_days' do
      it 'allows nil' do
        product = build(:product, account:, product_access_period_in_days: nil)
        expect(product).to be_valid
      end

      it 'is valid when greater than or equal to 1' do
        product = build(:product, account:, product_access_period_in_days: 5)
        expect(product).to be_valid
      end

      it 'is not valid when equal to 0' do
        product = build(:product, account:, product_access_period_in_days: 0)
        expect(product).not_to be_valid
      end

      it 'is not valid when negative' do
        product = build(:product, account:, product_access_period_in_days: -1)
        expect(product).not_to be_valid
      end

      it 'is not valid when non-integer' do
        product = build(:product, account:, product_access_period_in_days: 2.5)
        expect(product).not_to be_valid
      end
    end
  end

  describe 'unpublish!' do
    let(:product) do
      create(:product, account:, publication_status: { 'en' => true })
    end

    it 'unpublishes in english and fr' do
      product.unpublish!
      expect(product.reload.publication_status['en']).to eq(false)
      expect(product.reload.publication_status['fr']).to eq(false)
    end
  end
  describe '#yunoo_title' do
    context 'the title is translatable' do
      let(:product) do
        create(:product, account:).tap do |product|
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

  describe '#ordered_price_tiers' do
    let(:product) do
      create(
        :product,
        account:,
        price_tiers: [
          build(:price_tier, min: 11, max: 20, price_without_tax_cents: 100, price_with_tax_cents: nil),
          build(:price_tier, min: 1, max: 10, price_without_tax_cents: 120, price_with_tax_cents: nil),
          build(:price_tier, min: 31, max: nil, price_without_tax_cents: 120, price_with_tax_cents: nil),
          build(:price_tier, min: 21, max: 30, price_without_tax_cents: 120, price_with_tax_cents: nil)
        ]
      )
    end

    it 'orders price tiers by min and max' do
      ordered_tiers = product.ordered_price_tiers
      expect(ordered_tiers).to eq(ordered_tiers.sort_by { |tier| [tier.min, tier.max || Float::INFINITY] })
    end
  end

  describe '#tier_for_quantity' do
    let(:product) do
      create(
        :product,
        account:,
        price_tiers: [
          build(:price_tier, min: 1, max: 10, price_without_tax_cents: 100, price_with_tax_cents: 120),
          build(:price_tier, min: 11, max: 20, price_without_tax_cents: 100, price_with_tax_cents: 120)
        ]
      )
    end
    let(:first_tier) { product.ordered_price_tiers.first }
    let(:last_tier) { product.ordered_price_tiers.last }

    it 'finds the correct tier for a given quantity' do
      expect(product.tier_for_quantity(5)).to eq(first_tier)
      expect(product.tier_for_quantity(11)).to eq(last_tier)
    end

    it 'returns nil if the quantity is outside the range of tiers' do
      expect(product.tier_for_quantity(0)).to be_nil
      expect(product.tier_for_quantity(21)).to be_nil
    end
  end

  describe 'slug' do
    let(:product) do
      create(:product, account:)
    end

    describe 'slug generation on creation' do
      it 'if current locale is in french it generates the french slug' do
        I18n.with_locale(:fr) do
          expect(product.slug).to match(/^formation-\d+-fr$/)
        end
      end

      it 'if current locale is in english it generates the english slug' do
        I18n.with_locale(:en) do
          expect(product.slug).to match(/^formation-\d+-en$/)
        end
      end
    end
  end
end
