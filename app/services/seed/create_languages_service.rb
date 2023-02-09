module Seed
  class CreateLanguagesService < ApplicationService
    LANG_MAPPING = {
      fr: 'French',
      en: 'English',
      de: 'German',
      es: 'Spanish',
      it: 'Italian',
      ru: 'Russian',
      pt: 'Portuguese',
      nl: 'Dutch',
      ja: 'Japanese',
      ko: 'Korean',
      tr: 'Turkish',
      'zh-CN': 'Chinese'
    }
    def call
      LANG_MAPPING.each do |key, value|
        Language.create(
          code: key,
          name: value
        )
      end
    end
  end
end
