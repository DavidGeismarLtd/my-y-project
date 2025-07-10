class PresenceInLocaleValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, _value)
    iterable = record.send(options[:scope])

    unless iterable.respond_to?(:each)
      record.errors.add(attribute, :blank, message: 'scope is not iterable')
      return
    end
    # check that iterable.keys are included in I18n.available_locales
    # or add errors
    unless iterable.keys.map(&:to_s).all? { |element| I18n.available_locales.map(&:to_s).include?(element) }
      record.errors.add(attribute, :blank, message: 'iterable includes unprocessable locales')
      return
    end

    iterable.each do |locale, published|
      next unless published && record.send("#{attribute}_#{locale}").blank?

      record.errors.add(attribute, :blank, message: I18n.t('errors.messages.blank_in_locale'))
    end
  end
end
