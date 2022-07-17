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
        if: validation_conditions(locale, validations)
      )
    )
  end

  def self.validation_conditions(locale, validations)
    locale_condition = ->(x) { (x.current_locale_to_validate || I18n.locale.to_s) == locale.to_s }
    initial_condition = validations[:if]
    if initial_condition
      ->(x) { locale_condition.call(x) && initial_condition.call(x) }
    else
      locale_condition
    end
  end

  # def if_condition(initial_condition)
  #   if initial_condition.is_a?(Symbol)
  #     send(initial_condition)
  #   else
  #     initial_condition.call
  #   end
  # end
end
