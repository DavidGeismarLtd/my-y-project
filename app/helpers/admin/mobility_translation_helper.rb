module Admin
  module MobilityTranslationHelper
    def admin_mobility_title(mobility_key)
      <<-TRANSLATION_TITLE
        #{I18n.t('admin.mobility_translations.title_form')}
        #{mobility_string_translatable_title(mobility_key)} -
        #{attribute_translation(mobility_key)} -
        #{I18n.t('admin.mobility_translations.title_form_in')}
        #{params[mobility_key][:locale].upcase}
      TRANSLATION_TITLE
    end

    def translatable(mobility_key)
      @translatable ||= GlobalID::Locator.locate(
        params[mobility_key][:translatable][:value]
      )
    end

    def attribute_translation(mobility_key)
      I18n.t("activerecord.attributes.#{translatable(mobility_key).class.to_s.underscore}.#{params[mobility_key][:key]}")
    end

    def mobility_string_translatable_title(mobility_key)
      translatable(mobility_key)
        .present_for_translation(
          params[mobility_key][:key],
          params[mobility_key][:locale]
        )
    end
  end
end
