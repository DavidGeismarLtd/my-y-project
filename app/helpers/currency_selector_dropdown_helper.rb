module CurrencySelectorDropdownHelper
    def currency_selector_items
      items = []
      current_tenant.currencies.reject { |currency| currency.code == current_currency.code }.each do |currency|
        items << { name: currency.code, path: main_app.switch_currency_path(currency: currency.code, current_path: request.path), icon: "flag-icon flag-icon-#{currency.country_code.downcase}" }
      end
      items
    end
  end