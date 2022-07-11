module LocalesValidation
  def self.locales
    Language::SUPPORTED
  end

  def self.call(model, validations = {}, *keys)
    locales.each do |locale|
      validate_locale(locale, model, keys, validations)
    end
  end

  def self.validate_locale(locale, model, keys, validations = {})
    model.validates(
      *keys.map { |key| "#{key}_#{locale}" },
      validations.merge(
        if: -> { I18n.locale.to_s == locale.to_s }
      )
    )
  end
end
