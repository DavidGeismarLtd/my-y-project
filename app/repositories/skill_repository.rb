module SkillRepository
  extend ActiveSupport::Concern
  POLYMORPHIC_JOINS_RAW = "JOIN products_skills
      ON products_skills.skill_id = three_sixty_learning_skills.id
     JOIN products
      ON products.id = products_skills.product_id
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
          mobility_string_translations: {
            translatable_type: 'Product',
            key: 'publication_status',
            value: 'published',
            locale:
          }
        ).uniq
    }
  end
end
