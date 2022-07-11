module LanguageRepository
  # https://www.bigbinary.com/blog/extend-self-in-ruby
  # Reason is that Class is too heavy for creating only methods like double.
  # As we discussed earlier a class is supposed to have both data and behavior.
  # If the only thing you care about is behavior then ruby suggests to implement it as a module.
  extend self

  def in_published_products
    Language
      .joins({
               languages_products: {
                 product: :string_translations
               }
             })
      .where(
        mobility_string_translations: {
          locale: I18n.locale,
          translatable_type: 'Product',
          key: 'publication_status',
          value: 'published'
        }
      ).uniq
  end
end
