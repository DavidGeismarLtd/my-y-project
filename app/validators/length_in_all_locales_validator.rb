# lib/validators/length_in_all_locales_validator.rb
class LengthInAllLocalesValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, _value)
    available_locales = record.account.available_languages_codes
    min_length = options[:minimum]
    max_length = options[:maximum]

    available_locales.each do |locale|
      value_in_locale = value_in_locale(record, attribute, locale)
      next if value_in_locale.blank?

      if min_length && value_in_locale.length < min_length
        record.errors.add(attribute, "is too short (minimum is #{min_length} characters) for locale #{locale}")
      end

      if max_length && value_in_locale.length > max_length
        record.errors.add(attribute, "is too long (maximum is #{max_length} characters) for locale #{locale}")
      end
    end
  end

  private

  def value_in_locale(record, attribute, locale)
    record.send("#{attribute}_#{locale}")
  end
end
