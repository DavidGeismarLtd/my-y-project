module LanguageRepository
  extend ActiveSupport::Concern

  included do
    scope :in_i18n_published_products, lambda {
                                         in_published_products(I18n.locale)
                                       }

    scope :in_published_products, lambda { |locale|
      Language
        .joins({
                 languages_products: {
                   product: :string_translations
                 }
               })
        .where(
          mobility_string_translations: {
            locale: locale,
            translatable_type: 'Product',
            key: 'publication_status',
            value: 'published'
          }
        ).uniq
    }
  end
end
