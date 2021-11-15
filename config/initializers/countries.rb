require 'countries/iso3166'

ISO3166.configure do |config|
  config.locales = %i[fr en de es it ru pt]
end
