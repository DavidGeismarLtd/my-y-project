module SkillRepository
  extend ActiveSupport::Concern

  included do
    scope :visible_in_published_products, lambda { |locale = I18n.locale|
      joins(:products)
        .where(products: { is_published: true })
        .where("products.publication_status -> :locale = 'true'::jsonb", locale: locale.to_s)
        .distinct
    }
  end
end
