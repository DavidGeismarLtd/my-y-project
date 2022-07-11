module ProductRepository
  # https://www.bigbinary.com/blog/extend-self-in-ruby
  # Reason is that Class is too heavy for creating only methods like double.
  # As we discussed earlier a class is supposed to have both data and behavior.
  # If the only thing you care about is behavior then ruby suggests to implement it as a module.
  extend self

  def index
    Product
      .i18n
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

  def filter_by_skill(skill_id, scope = Product)
    scope.joins(
      "JOIN learning_items_skills
        ON products.learning_item_id = learning_items_skills.learning_item_id"
    )
         .where('learning_items_skills.skill_id = (?)', skill_id)
  end

  def filter_by_language(language_id, scope = Product)
    scope
      .includes(:languages_products)
      .where('languages_products.language_id': language_id)
  end

  def filter_by_skills(skill_ids, scope = Product)
    scope.joins(
      "JOIN learning_items_skills
        ON products.learning_item_id = learning_items_skills.learning_item_id"
    )
         .where('learning_items_skills.skill_id IN (?)', skill_ids)
  end

  def filter_by_languages(language_ids, scope = Product)
    scope
      .includes(:languages_products)
      .where('languages_products.language_id IN (?)', language_ids)
  end
end
