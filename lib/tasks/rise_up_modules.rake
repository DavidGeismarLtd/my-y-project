
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :rise_up_modules do
  desc 'fix description'
  task fix_descriptions: :environment do 
    RiseUp::Module.find_each do |ru_module|
      ru_module.account.available_languages_codes.each do |language_code|
        description = ru_module.send("description_#{language_code}")
        ru_module.send("description_#{language_code}=", Nokogiri::HTML(description).text)
        ru_module.save(validate: false)
      end
    end
  end
end
