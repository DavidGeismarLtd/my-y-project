class FilterProductsService < ApplicationService
  attr_accessor :params

  PRODUCT_FILTERS = {
    query: :search_by_yunoo_title_or_short_description,
    skill_ids: :filter_by_skill_slugs,
    category_id: :filter_by_category_slug,
    stripe_checkout_mode_ids: :filter_by_stripe_checkout_modes,
    stripe_checkout_mode: :filter_by_stripe_checkout_mode,
    language_id: :filter_by_language_slug,
    skill_id: :filter_by_skill_slug,
    language_ids: :filter_by_language_slugs,
    funding_ids: :filter_by_fundings,
    funding: :filter_by_funding
  }.freeze

  def initialize(params)
    self.params = params
    super()
  end

  def apply_filters_on_scope(scope, params, filters)
    filters.each do |key, filter|
      datum = params[key]
      # For some reason this is necessary on social media campaigns
      # that sends back ActionController::Parameters {"0"=>"management"} permitted: false
      # binding.pry
      datum = datum.values if datum.is_a?(ActionController::Parameters)
      next unless datum.present?

      scope = scope.send filter, datum
    end
    scope
  end

  def call
    apply_filters_on_scope(
      Product.published_in_current_locale,
      params,
      PRODUCT_FILTERS
    ).ordered_by_language(I18n.locale)
  end
end
