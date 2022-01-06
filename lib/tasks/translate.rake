# frozen_string_literal: true

# TODO: add logs
namespace :translations do
  desc 'Translate'
  task :create_translation_file, %i[target_language] => [:environment] do |_task, args|


    def translate(string, target_language)
      res = EasyTranslate.translate(string, to: target_language, key: ENV['GOOGLE_TRANSLATE_API_KEY'])
      puts res
      puts '-----------------------------'
      res
    end

    def process(hash, target_language)
      hash.inject({}) do |h, pair|
        key, value = pair
        puts '-----------------------------'
        puts "translating #{key}...."
        h[key] = value.kind_of?(Hash) ? process(value, target_language) : translate(value, target_language)
        h
      end
    end

    directory = "config/locales/"
    canonical_translations_en = YAML.load_file("#{Rails.root}/config/locales/en.yml")['en']
    File.open("#{Rails.root}/config/locales/#{args[:target_language]}.yml", 'w') do |out|
      YAML.dump({ args[:target_language] => process(canonical_translations_en, args[:target_language]) }, out)
    end
  end
end
