module LangSwitchDropdownHelper
    def lang_switch_flag(language, size = nil)
      languageFlag = case language.code.downcase
      when "en"
         "gb"
      else
        language.code.downcase
      end
      "flag-icon outline outline-[1px] rounded-[2px] outline-riseup-inputs-border-default flag-icon-#{languageFlag} #{size}"
    end
    def lang_switch_items
      items = []
      current_tenant.languages.each do |language|
        items << { name: t("languages.#{language.code}"), icon: lang_switch_flag(language, "text-lg"), path: maglev_switch_locale_path(language.code), selected: language.code == I18n.locale.to_s }
      end
      items
    end
  end