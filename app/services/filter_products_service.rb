require 'digest/sha1'
class FilterProductsService < ApplicationService
  attr_accessor :params, :scope

  PRODUCT_FILTERS = {
    query: :search_by_yunoo_title_or_short_description,
    skill_ids: :filter_by_skill_slugs,
    category_id: :filter_by_category_slug,
    category_ids: :filter_by_category_slugs,
    acquisition_mode_ids: :filter_by_acquisition_modes,
    acquisition_mode: :filter_by_acquisition_mode,
    language_id: :filter_by_language_slug,
    skill_id: :filter_by_skill_slug,
    language_ids: :filter_by_language_slugs,
    funding_ids: :filter_by_fundings,
    funding: :filter_by_funding,
    entity_ids: :filter_by_entity_slugs,
    duration_range: :filter_by_duration_range,
  }.freeze

  def initialize(params, scope = Product.published_in_current_locale.ordered.recent_first)
    self.params = params
    self.scope = scope
    super()
  end

  def self.include_product_filter?(params)
    (PRODUCT_FILTERS.keys & params.keys).count.positive?
  end

  def self.build_cache_keys(current_account_id, params, catalog_id = nil)
    cache_key = ''
    cache_key_entries = []
    cache_key_entries.push "catalogs/#{catalog_id}" if catalog_id.present?
    PRODUCT_FILTERS.keys.each do |param_key|
      if params.has_key? param_key
        if params[param_key].is_a? String
          cache_key_entries.push "#{param_key}/#{params[param_key]}"
        elsif params[param_key].is_a?(ActionController::Parameters)
          cache_key_entries.push "#{param_key}/#{params[param_key].values.sort.map(&:to_s)}"
        elsif params[param_key].present?
          cache_key_entries.push "#{param_key}/#{params[param_key].sort.map(&:to_s)}"
        end
      end
    end
    cache_key = cache_key_entries.empty? ? 'all' : cache_key_entries.join('/')
    ::Cache::Service.instance.build_cache_key(current_account_id, 'filter_product', cache_key)
  end

  def apply_filters_on_scope(scope, params, filters)
    filters.each do |key, filter|
      datum = params[key]
      # For some reason this is necessary on social media campaigns
      # that sends back ActionController::Parameters {"0"=>"management"} permitted: false
      datum = datum.values if datum.is_a?(ActionController::Parameters)
      next unless datum.present?

      scope = scope.send filter, datum
    end
    scope
  end

  def call
    apply_filters_on_scope(
      scope,
      params,
      PRODUCT_FILTERS
    ).ordered_by_language(I18n.locale)
  end
end
