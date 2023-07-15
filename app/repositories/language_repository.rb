module LanguageRepository
  extend ActiveSupport::Concern

  included do
    # within product published in locale
    # returns all the language availables
    scope :in_published_products, lambda { |locale|
      # Get the codes of all published languages in products
      joins(:products)
        .where(products: { is_published: true })
        .where("products.publication_status -> :locale = 'true'::jsonb", locale:)
        .distinct
    }
  end
end
