class PresenceInAllLocalesValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, _value)
    available_locales = record.account.available_languages_codes
    available_locales.each do |locale|
      if value_in_locale(record, attribute, locale).blank?
        record.errors.add(attribute, "must be present in locale #{locale}")
      end
    end
  end

  private

  def value_in_locale(record, attribute, locale)
    record.send("#{attribute}_#{locale}")
  end
end
