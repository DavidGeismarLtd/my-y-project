class ApplicationRecord < ActiveRecord::Base
  include TranslatableSupport
  include LocalesValidationSupport
  self.abstract_class = true

  def allowed_locales
    return account.available_languages_codes if account

    Language::SUPPORTED
  end
end
