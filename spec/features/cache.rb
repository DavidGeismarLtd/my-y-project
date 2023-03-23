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

  before(:all) do
    Rails.cache.clear
  end

  context 'Build cache' do
    context 'first visit cache is clear' do
      it 'has an empty cache' do
        expect(::Cache::Service.instance.cached_keys).to eq([])
      end
      it 'builds cache for current account' do
        spec_helper_silence_stdout do
          visit products_path('fr')
        end
        cache_keys = ::Cache::Service.instance.cached_keys
        current_user = ::Account.first
        expect(cache_keys).not_to eq([])
        expect(cache_keys.select { |k| !k.starts_with?("#{current_user.id}__") }.count).to eq(0)
      end
    end
  end

  context 'Clear cache' do
    context 'first visit cache is clear' do
      it 'has an empty cache' do
        expect(::Cache::Service.instance.cached_keys).to eq([])
      end
      it 'clears cache for account' do
        spec_helper_silence_stdout do
          visit products_path('fr')
        end
        expect(::Cache::Service.instance.cached_keys).not_to eq([])
        current_user = ::Account.first
        current_user.save!
        expect(::Cache::Service.instance.cached_keys.select do |k|
                 !k.starts_with?("#{current_user.id}__")
               end.count).to eq(0)
      end
      # it 'clears cache for products' do
      #   spec_helper_silence_stdout do
      #     visit products_path('fr')
      #   end
      #   Rails.cache.delete_matched("#{account_id}__*__filter_product__*")
      #   Rails.cache.delete_matched("*products/#{id}*")
      #   # spec_helper_silence_stdout do
      #   #   visit products_path('fr')
      #   # end
      #   # expect(::Cache::Service.instance.cached_keys).not_to eq([])
      #   # current_user = ::Account.first
      #   # current_user.save!
      #   # expect(::Cache::Service.instance.cached_keys.select{|k| !k.starts_with?("#{current_user.id}__")}.count).to eq(0)
      # end
    end
  end
end
