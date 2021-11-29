module Admin
  module MobilityTranslationHelper
    def admin_mobility_title(mobility_key)
      "#{I18n.t('admin.mobility_translations.title_form')} #{mobility_string_translatable_title(mobility_key)} - #{params[mobility_key][:key]} #{I18n.t('admin.mobility_translations.title_form_in')} #{params[mobility_key][:locale].upcase}"
    end

    def mobility_string_translatable_title(mobility_key)
      GlobalID::Locator.locate(
        params[mobility_key][:translatable][:value]
      ).present_for_translation
    end
  end
end
