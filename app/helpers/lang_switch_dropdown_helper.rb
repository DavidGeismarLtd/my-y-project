module LangSwitchDropdownHelper
    def lang_switch_items
      items = []
      current_tenant.languages.reject { |language| language.code == I18n.locale.to_s }.each do |language|
        items << { name: language.code.upcase, path: maglev_switch_locale_path(language.code) }
      end
      items
    end
  end