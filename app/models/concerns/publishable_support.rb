module PublishableSupport
  extend ActiveSupport::Concern

  PUBLICATION_STATUS_ORDER = %i[published draft]
  included do
    before_save :update_is_published
    after_save :verify_single_catalog_publication, if: -> { account.catalog_mode_single? && catalogs.empty? }
    scope :published_in_any_locale, -> { where(is_published: true) }
    # find all products that are published in locale AND locale
    scope :published_in_all_given_locales, lambda { |locales|
      where(locales.map { |locale| "(publication_status ->> '#{locale}')::boolean = true" }.join(' AND '))
    }
    scope :published_in_locale, lambda { |locale = I18n.locale|
      where('publication_status ->> ? = ?', locale, 'true')
    }
  end

  def publication_status
    self[:publication_status] || default_publication_status
  end

  def update_is_published
    self.is_published = publication_status.values.any?
  end

  def default_publication_status
    # exclude the default currency from the list
    account.available_languages_codes.each_with_object({}) do |code, hash|
      hash[code] = false
    end
  end

  def published_in_langs
    publication_status.map do |locale, published|
      locale if published
    end
  end

  private

  def verify_single_catalog_publication
    return unless account.catalog_mode_single?

    CatalogsProduct.create!(product: self, catalog: account.default_catalog, account:)
  end

  def boolean?(value)
    value.is_a?(TrueClass) || value.is_a?(FalseClass)
  end

  def valid_lang_code?(lang_code)
    account.available_languages_codes.include?(lang_code)
  end
end
