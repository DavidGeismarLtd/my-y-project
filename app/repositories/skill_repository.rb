module SkillRepository
  # https://www.bigbinary.com/blog/extend-self-in-ruby
  # Reason is that Class is too heavy for creating only methods like double.
  # As we discussed earlier a class is supposed to have both data and behavior.
  # If the only thing you care about is behavior then ruby suggests to implement it as a module.
  extend self

  def visible_in_published_products
    Skill
      .includes(:string_translations)
      .joins(
        polymorphic_joins_raw
      )
      .where(
        learning_items_skills: { visible: true },
        mobility_string_translations: {
          translatable_type: 'Product',
          key: 'publication_status',
          value: 'published',
          locale: I18n.locale
        }
      ).uniq
  end

  def polymorphic_joins_raw
    "JOIN learning_items_skills
      ON learning_items_skills.skill_id = skills.id
     JOIN products
      ON products.learning_item_id = learning_items_skills.learning_item_id
      AND products.learning_item_type = learning_items_skills.learning_item_type
     JOIN mobility_string_translations
      ON mobility_string_translations.translatable_id = products.id
      AND mobility_string_translations.translatable_type = 'Product'"
  end
end
