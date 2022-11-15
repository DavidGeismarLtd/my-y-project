class ApplicationRecord < ActiveRecord::Base
  include TranslatableSupport
  include LocalesValidationSupport
  include PresentSelectOptionsSupport

  self.abstract_class = true
  attr_accessor :current_locale_to_validate

  def allowed_locales
    return account.available_languages_codes if account

    Language::SUPPORTED
  end
end
