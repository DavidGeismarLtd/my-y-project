# == Schema Information
#
# Table name: products
#
#  id                               :bigint           not null, primary key
#  cpf_training_url                 :string
#  display_price_kind               :string           default("price_without_tax")
#  duration_in_hours                :integer          default(0)
#  duration_in_minutes              :integer          default(0)
#  funding                          :string
#  learning_item_type               :string
#  only_show_in_available_languages :boolean          default(FALSE)
#  order                            :integer
#  price_cents                      :integer          default(0)
#  price_recurring_interval         :string
#  price_without_tax_cents          :integer          default(0)
#  ranking_percentage               :integer
#  sessions_selection_mode          :string           default("automatic_earliest_start_date_with_future_end_date")
#  stripe_checkout_mode             :string           default("payment")
#  stripe_payment_mode              :string           default("test")
#  stripe_product_description       :string
#  stripe_product_name              :string
#  user_deactivation_period_in_days :integer
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  account_id                       :bigint
#  author_id                        :bigint
#  learning_item_id                 :integer
#  stripe_live_price_id             :string
#  stripe_live_product_id           :string
#  stripe_test_price_id             :string
#  stripe_test_product_id           :string
#
# Indexes
#
#  index_products_on_account_id  (account_id)
#  index_products_on_author_id   (author_id)
#
# Foreign Keys
#
#  fk_rails_...  (author_id => authors.id)
#
require 'rails_helper'

RSpec.describe Product, type: :model do
  let(:account) { create(:account, :with_global_config) }

  describe 'unpublish!' do
    let(:product) do
      create(:product, :with_program, account:).tap do |product|
        product.publication_status_en = 'published'
        product.save!
      end
    end

    it 'unpublishes in english and fr' do
      product.unpublish!
      expect(product.reload.publication_status_en).to eq('draft')
      expect(product.reload.publication_status_fr).to eq('draft')
    end
  end
  describe '#yunoo_title' do
    context 'the title is translatable' do
      let(:product) do
        create(:product, :with_program, account:).tap do |product|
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
      create(:product, :with_program, account:, yunoo_title_en: 'English name',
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
          product.save(validate: false)
          expect(product.slug).to eq('french-name')
        end
      end
    end

    describe 'slug re-generation' do
      it 'should regenerate the slug when the title is updated' do
        # rework necessary on slugs for regeneration
        pending
        I18n.with_locale(:en) do
          expect(product.slug).to eq('english-name')
          product.update!(yunoo_title_en: 'New english name')

          expect(product.slug).to eq('new-english-name')
        end

        I18n.with_locale(:fr) do
          product.save!
          expect(product.slug).to eq('french-name')
        end
      end
    end
  end
end
