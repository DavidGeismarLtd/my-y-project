module PublishableSupport
  extend ActiveSupport::Concern

  PUBLICATION_STATUS_ORDER = %i[published draft]
  included do
    validate :check_publication_status
    after_save :update_is_published, if: :saved_change_to_publication_status?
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

  # def publication_status=(value)
  #   self[:publication_status] = value.to_json
  # end

  def update_is_published
    self.is_published = publication_status.values.any?
    save! if is_published_changed?
  end

  def default_publication_status
    # exclude the default currency from the list
    account.available_languages_codes.each_with_object({}) do |code, hash|
      hash[code] = false
    end
  end

  def check_publication_status
    hash_publication_status = parse_publication_status
    return unless valid_publication_status?(hash_publication_status)

    hash_publication_status.each do |lang_code, published_value|
      errors.add(:publication_status, "value for #{lang_code} must be true or false") unless boolean?(published_value)
      errors.add(:publication_status, "#{lang_code} is not a valid language code") unless valid_lang_code?(lang_code)
    end
  end

  def published_in_langs
    pub_status_hash = publication_status.is_a?(Hash) ? publication_status : JSON.parse(publication_status)
    pub_status_hash.map do |locale, published|
      locale if published
    end
  end

  private

  def parse_publication_status
    return publication_status if publication_status.is_a?(Hash)

    JSON.parse(publication_status)
  rescue JSON::ParserError
    errors.add(:publication_status, 'must be a valid JSON hash')
    nil
  end

  def boolean?(value)
    value.is_a?(TrueClass) || value.is_a?(FalseClass)
  end

  def valid_lang_code?(lang_code)
    account.available_languages_codes.include?(lang_code)
  end

  def valid_publication_status?(publication_status)
    return true if publication_status.is_a?(Hash)

    errors.add(:publication_status, 'must be a hash')
    false
  end
end
