class FilterProductsService < ApplicationService
  attr_accessor :params

  def initialize(params)
    self.params = params
    super()
  end

  # refactor propostion by ben to explore
  # PRODUCT_FILTERS = {
  #    skill_id: :filter_by_skill
  # }.freeze
  #
  # def apply_filters_on_scope(scope, params, filters)
  # filters.each do |key, filter|
  #   datum = params[key]
  #   next unless datum.present?
  #   scope = scope.send filter, datum
  # end
  # scope
  # end
  #
  # def utilisation_de_la_fonction
  #   filtered_products = apply_filters_on_scope(Product, params, PRODUCT_FILTERS)
  # end
  def call
    filtered_products = visible_products
    if params[:skill_ids].present?
      filtered_products = filtered_products.filter_by_skills(
        params[:skill_ids]
      )
    end

    if params[:stripe_checkout_mode_ids].present?
      filtered_products = filtered_products.where(
        stripe_checkout_mode: params[:stripe_checkout_mode_ids]
      )
    end

    if params[:language_id]
      filtered_products = filtered_products.filter_by_language(
        params[:language_id],
        filtered_products
      )
    end

    if params[:skill_id]
      filtered_products = filtered_products.filter_by_skill(
        params[:skill_id],
        filtered_products
      )
    end

    filtered_products = filtered_products.where(stripe_checkout_mode: params[:checkout_mode]) if params[:checkout_mode]

    if params[:language_ids].present?
      filtered_products = filtered_products.filter_by_skills(
        params[:language_ids]
      )
    end

    filtered_products
      .ordered_by_language(I18n.locale)
      .decorate
      .uniq
  end

  def visible_products
    @visible_products ||= Product.published_in_current_locale
  end
end
