module LangSwitchDropdownHelper
    def lang_switch_flag(language, size = nil)
      language_flag = case language.code.downcase
      when "en"
         "gb"
      when "ar"
        "sa"
      else
        language.code.downcase
      end
      "flag-icon outline outline-[1px] rounded-[2px] outline-riseup-inputs-border-default flag-icon-#{language_flag} #{size}"
    end
  end
