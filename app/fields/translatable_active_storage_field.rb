require 'administrate/field/base'

class TranslatableActiveStorageField < Administrate::Field::ActiveStorage
  def self.permitted_attribute(attr, _options = nil)
    I18n.available_locales.map do |locale|
      "#{attr}_#{locale}".downcase.underscore
    end
  end

  def show_preview_variant
    options.fetch(:show_preview_variant, nil)
  end

  # Returns the attachment for the given locale
  def attachment_for_locale(locale)
    resource.send("#{attribute}_#{locale}".downcase.underscore).attached? ? resource.send("#{attribute}_#{locale}".downcase.underscore) : nil
  end

  # Override attachments method to handle locale-specific attachments
  def attachments
    ::Language::SUPPORTED.map { |locale| attachment_for_locale(locale) }.compact
  end
end
