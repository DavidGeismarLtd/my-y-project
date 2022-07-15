module LocalesValidation
  def self.locales
    account = ActsAsTenant.current_tenant

    return account.available_languages_codes if account

    Language::SUPPORTED
  end

  def self.call(model, *keys, validations)
    locales.each do |locale|
      validate_locale(locale, model, keys, validations)
    end
  end

  def self.validate_locale(locale, model, keys, validations = {})
    model.validates(
      *keys.map { |key| "#{key}_#{locale}" },
      validations.merge(
        if: -> { (current_locale_to_validate || I18n.locale.to_s) == locale.to_s }
      )
    )
  end

  def self.validation_conditions(locale, validations)
    locale_condition = -> { (current_locale_to_validate || I18n.locale.to_s) == locale.to_s }
    initial_condition = validations[:if]
    if initial_condition
      ->(x) { locale_condition.call && initial_condition.call(x) }
    else
      locale_condition
    end
  end
end
