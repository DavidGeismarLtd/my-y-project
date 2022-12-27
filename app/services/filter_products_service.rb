class FilterProductsService < ApplicationService
  attr_accessor :params

  PRODUCT_FILTERS = {
    skill_ids: :filter_by_skill_slugs,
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
      next unless datum.present?

      scope = scope.send filter, datum
    end
    scope
  end

  def call
    apply_filters_on_scope(
      Product.includes(
        { program: :author },
        { program: { author: [{ avatar_attachment: :blob }, :string_translations] } },
        { program_learning_items_skills: :program_skills }
      ).published_in_current_locale,
      params,
      PRODUCT_FILTERS
    ).ordered_by_language(I18n.locale)
      .decorate
      .uniq
  end
end
