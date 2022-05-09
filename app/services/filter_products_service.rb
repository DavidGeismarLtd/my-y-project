class FilterProductsService
  def initialize(params)
    @params = params
  end

  def perform
    filtered_products = visible_products
    filtered_products = filtered_products.where.not(id: unavailable_product_ids_for_current_locale)

    if @params[:skill_ids].present?
      skill_ids = Skill.where(slug: @params[:skill_ids]).pluck(:id)
      filtered_products = filtered_products
                          .includes(learning_item: :learning_items_skills)
                          .joins(
                            'JOIN learning_items_skills ON products.learning_item_id = learning_items_skills.learning_item_id'
                          )
                          .where(
                            'learning_items_skills.skill_id IN (?)', skill_ids
                          )
    end

    if @params[:stripe_checkout_mode_ids].present?
      filtered_products = filtered_products.where(stripe_checkout_mode: @params[:stripe_checkout_mode_ids])
    end

    if @params[:language_id]
      language_id = Language.friendly.find(@params[:language_id]).id
      filtered_products = filtered_products.includes(:languages_products).where('languages_products.language_id': language_id)
    end

    if @params[:skill_id]
      skill_id = Skill.friendly.find(@params[:skill_id]).id
      filtered_products = filtered_products
                          .preload(learning_item: :learning_items_skills)
                          .joins(
                            'JOIN learning_items_skills ON products.learning_item_id = learning_items_skills.learning_item_id'
                          )
                          .where('learning_items_skills.skill_id': skill_id)
    end

    if @params[:language_ids].present?
      language_ids = Language.where(slug: @params[:language_ids]).pluck(:id)
      filtered_products = filtered_products.includes(:languages_products).where('languages_products.language_id IN (?)',
                                                                                language_ids)
    end
    filtered_products = filtered_products.ordered_by_language(I18n.locale).decorate.uniq
  end

  def visible_products
    @visible_products ||= Product
                          .visible
                          .includes([
                                      { image_cover_attachment: :blob },
                                      { program: {
                                        author: { avatar_attachment: :blob }
                                      } },
                                      { author: :string_translations },
                                      { program_skills: :string_translations },
                                      { group_skills: :string_translations },
                                      :learning_item,
                                      :image_cover_attachment,
                                      :string_translations,
                                      :languages_products,
                                      :languages
                                    ])
                          .where.not(learning_item_type: 'Session')
  end

  def unavailable_product_ids_for_current_locale
    current_website_language = Language.find_by_code(I18n.locale)
    if current_website_language
      Product.visible.joins(:languages_products)
             .where.not('languages_products.language_id IN (?)', current_website_language.id)
             .where(only_show_in_available_languages: true)
             .pluck(:id)
    end
  end
end
