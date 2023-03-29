# frozen_string_literal: true

require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')
# require Rails.root.join('spec', 'contexts', 'features', 'direct_buy_context')

RSpec.describe 'Cache', type: :feature do
  include_context 'basic_account_context'
  include_context 'features_base_context'
  # include_context 'direct_buy_context'

  let(:learning_item) do
    create(
      :program,
      account:
    )
  end
  let(:product) { create(:product, learning_item:, account:) }
  let(:category) { create(:category, account:) }
  let(:skill) { create(:skill, account:) }
  let(:category_product) { create(:category_product, account:) }
  let(:product_skill) { create(:products_skill, product:, skill:) }
  # let(:page) { create(:page, account:) }

  before(:each) do
    Rails.cache.clear
  end

  describe 'Build cache' do
    context 'first visit cache is clear' do
      it 'has an empty cache' do
        expect(::Cache::Service.instance.cached_keys).to eq([])
      end
      it 'builds cache for current account' do
        spec_helper_silence_stdout do
          visit products_path('fr')
        end
        cache_keys = ::Cache::Service.instance.cached_keys
        current_tenant = account
        expect(cache_keys).not_to eq([])
        expect(cache_keys.select { |k| !k.starts_with?("//data/accounts/#{current_tenant.id}") }.count).not_to eq(0)
      end
    end
  end

  describe 'Clear cache' do
    context 'cache by models' do
      it 'has an empty cache' do
        expect(::Cache::Service.instance.cached_keys).to eq([])
      end
      it 'clears cache for accounts' do
        spec_helper_silence_stdout do
          visit products_path('fr')
        end
        expect(::Cache::Service.instance.cached_keys).not_to eq([])
        current_tenant = account
        current_tenant.save!
        expect(::Cache::Service.instance.cached_keys.select do |k|
                 k.include?("accounts/#{current_tenant.id}")
               end.count).to eq(0)
      end
      it 'clears cache for products' do
        spec_helper_silence do
          product_id = product.id
          visit products_path('fr')
        end
        expect(::Cache::Service.instance.cached_keys).not_to eq([])
        product.save!
        expect(::Cache::Service.instance.cached_keys.select do |k|
          k.include?("products/#{product.id}")
        end.count).to eq(0)
      end
      it 'clears cache for products/skills' do
        spec_helper_silence do
          product_id = product.id
          skill_id = skill.id
          visit products_path('fr')
        end
        expect(::Cache::Service.instance.cached_keys).not_to eq([])
        skill.save!

        expect(::Cache::Service.instance.cached_keys.select do |k|
          k.include?("skills/#{skill.id}") || k.ends_with?('skills')
        end.count).to eq(0)
      end
      it 'clears cache for products/category' do
        spec_helper_silence do
          product_id = product.id
          category_id = category.id
          visit products_path('fr')
        end
        expect(::Cache::Service.instance.cached_keys).not_to eq([])
        category.save!
        expect(::Cache::Service.instance.cached_keys.select do |k|
          k.include?("categories/#{category.id}") || k.ends_with?('categories')
        end.count).to eq(0)
      end
      it 'clears cache for pages' do
        catalogue_page = Page.find_by(account:, name: 'catalogue')
        spec_helper_silence do
          visit products_path('fr')
        end
        expect(::Cache::Service.instance.cached_keys).not_to eq([])
        catalogue_page.save!
        expect(::Cache::Service.instance.cached_keys.select do |k|
          k.include?("pages/#{catalogue_page.name}")
        end.count).to eq(0)
      end
    end
  end
end
