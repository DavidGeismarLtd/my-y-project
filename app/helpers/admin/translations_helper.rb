module Admin
  module TranslationsHelper
    def translations_as_json(key)
      translations = I18n.backend.send(:translations)
      translations_for_key = translations[I18n.locale.to_sym][:admin][key.to_sym]

      # Convert translations to JSON
      translations_for_key.to_json
    end
  end
end
