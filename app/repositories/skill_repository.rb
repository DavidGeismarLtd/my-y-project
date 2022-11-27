module SkillRepository
  extend ActiveSupport::Concern
  POLYMORPHIC_JOINS_RAW = "JOIN learning_items_skills
      ON learning_items_skills.skill_id = skills.id
     JOIN products
      ON products.learning_item_id = learning_items_skills.learning_item_id
      AND products.learning_item_type = learning_items_skills.learning_item_type
     JOIN mobility_string_translations
      ON mobility_string_translations.translatable_id = products.id
      AND mobility_string_translations.translatable_type = 'Product'"

  included do
    scope :visible_in_published_products, lambda { |locale = I18n.locale|
      includes(:string_translations)
        .joins(
          POLYMORPHIC_JOINS_RAW
        )
        .where(
          learning_items_skills: { visible: true },
          mobility_string_translations: {
            translatable_type: 'Product',
            key: 'publication_status',
            value: 'published',
            locale: locale
          }
        ).uniq
    }
  end
end
