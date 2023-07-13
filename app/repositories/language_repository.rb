module LanguageRepository
  extend ActiveSupport::Concern

  included do
    scope :in_published_products, lambda { |_locale|
      # Get the codes of all published languages in products
      published_languages_codes = Product.pluck(:publication_status)
                                         .flat_map { |ps| ps.select { |_k, v| v }.keys }
                                         .uniq

      # Find the languages with those codes
      where(code: published_languages_codes)
    }
  end
end
