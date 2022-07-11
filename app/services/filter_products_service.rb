class FilterProductsService < ApplicationService
  def initialize(params)
    @params = params
    super()
  end

  def call
    filtered_products = visible_products
    if @params[:skill_ids].present?
      filtered_products = ProductRepository.filter_by_skills(
        skill_ids,
        filtered_products
      )
    end

    if @params[:stripe_checkout_mode_ids].present?
      filtered_products = filtered_products.where(
        stripe_checkout_mode: @params[:stripe_checkout_mode_ids]
      )
    end

    if @params[:language_id]
      filtered_products = ProductRepository.filter_by_language(
        language_id,
        filtered_products
      )
    end

    if @params[:skill_id]
      filtered_products = ProductRepository.filter_by_skill(
        skill_id,
        filtered_products
      )
    end

    if @params[:checkout_mode]
      filtered_products = filtered_products.where(stripe_checkout_mode: @params[:checkout_mode])
    end

    if @params[:language_ids].present?
      filtered_products = ProductRepository.filter_by_skills(
        language_ids,
        filtered_products
      )
    end
    filtered_products
      .ordered_by_language(I18n.locale)
      .decorate
      .uniq
  end

  private

  def language_ids
    @language_ids ||= Language.where(slug: @params[:language_ids]).pluck(:id)
  end

  def skill_ids
    @skill_ids ||= Skill.where(slug: @params[:skill_ids]).pluck(:id)
  end

  def skill_id
    @skill_id ||= Skill.friendly.find(@params[:skill_id]).id
  end

  def language_id
    @language_id ||= Language.friendly.find(@params[:language_id]).id
  end

  def visible_products
    @visible_products ||= ProductRepository.index
  end
end
