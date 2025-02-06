module CurrencySelectorDropdownHelper
    def currency_selector_items()
      items = []
      current_tenant.currencies.each do |currency|
        items << { name: "<span class='font-semibold mr-2'>#{currency_symbol(currency)}</span> #{currency.code}", path: main_app.switch_currency_path(currency: currency.code, current_path: request.path), selected: current_currency.code == currency.code }
      end
      items
    end
  end