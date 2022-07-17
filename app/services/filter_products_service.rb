class FilterProductsService < ApplicationService
  attr_accessor :params

  PRODUCT_FILTERS = {
    skill_ids: :filter_by_skills,
    stripe_checkout_mode_ids: :filter_by_stripe_checkout_modes,
    stripe_checkout_mode: :filter_by_stripe_checkout_mode,
    language_id: :filter_by_language,
    skill_id: :filter_by_skill,
    language_ids: :filter_by_languages
  }.freeze

  def initialize(params)
    self.params = params
    super()
  end

  def apply_filters_on_scope(scope, params, filters)
    filters.each do |key, filter|
      datum = params[key]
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
      .decorate
      .uniq
  end
end
