class CreateCurrencies < ActiveRecord::Migration[7.0]
  def change
    create_table :currencies do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.string :country_code, null: false
      t.timestamps
    end
    currencies = [
      { code: 'USD', name: 'United States Dollar', country_code: 'US' },
      { code: 'EUR', name: 'Euro', country_code: 'EU' },
      { code: 'JPY', name: 'Japanese Yen', country_code: 'JP' },
      { code: 'GBP', name: 'British Pound Sterling', country_code: 'GB' },
      { code: 'AUD', name: 'Australian Dollar', country_code: 'AU' },
      { code: 'CAD', name: 'Canadian Dollar', country_code: 'CA' },
      { code: 'CHF', name: 'Swiss Franc', country_code: 'CH' },
      { code: 'CNY', name: 'Chinese Yuan', country_code: 'CN' },
      { code: 'SEK', name: 'Swedish Krona', country_code: 'SE' },
      { code: 'NZD', name: 'New Zealand Dollar', country_code: 'NZ' },
      { code: 'MXN', name: 'Mexican Peso', country_code: 'MX' },
      { code: 'SGD', name: 'Singapore Dollar', country_code: 'SG' },
      { code: 'HKD', name: 'Hong Kong Dollar', country_code: 'HK' },
      { code: 'NOK', name: 'Norwegian Krone', country_code: 'NO' },
      { code: 'KRW', name: 'South Korean Won', country_code: 'KR' },
      { code: 'TRY', name: 'Turkish Lira', country_code: 'TR' },
      { code: 'RUB', name: 'Russian Ruble', country_code: 'RU' },
      { code: 'INR', name: 'Indian Rupee', country_code: 'IN' },
      { code: 'BRL', name: 'Brazilian Real', country_code: 'BR' },
      { code: 'ZAR', name: 'South African Rand', country_code: 'ZA' }
    ]

    currencies.each do |currency|
      Currency.create(currency)
    end
  end
end
