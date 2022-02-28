class FilterProductsService
  def initialize(params)
    @params = params
  end

  def perform
    filtered_products = Product
                        .visible
                        .includes([
                                    { image_cover_attachment: :blob },
                                    { program: {
                                      author: { avatar_attachment: :blob }
                                    } },
                                    { program: :visible_programs_skills },
                                    { program: :author },
                                    :image_cover_attachment,
                                    :languages_products,
                                    :languages
                                  ])

    if @params[:skill_ids].present?
      skill_ids = Skill.where(slug: @params[:skill_ids]).pluck(:id)
      filtered_products = filtered_products.joins(program: :visible_programs_skills).where('skill_id IN (?)', skill_ids)
    end

    if @params[:language_id]
      language_id = Language.friendly.find(@params[:language_id]).id
      filtered_products = filtered_products.joins(:languages_products).where('languages_products.language_id': language_id)
    end

    if @params[:skill_id]
      skill_id = Skill.friendly.find(@params[:skill_id]).id
      filtered_products = filtered_products.joins(program: :visible_programs_skills).where('products_skills.skill_id': skill_id)
    end

    if @params[:language_ids].present?
      language_ids = Language.where(slug: @params[:language_ids]).pluck(:id)
      filtered_products = filtered_products.joins(:languages_products).where('languages_products.language_id IN (?)',
                                                                             language_ids)
    end
    filtered_products = filtered_products.ordered_by_language(I18n.locale).decorate.uniq
  end
end
