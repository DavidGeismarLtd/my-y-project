# frozen_string_literal: true

module RiseUp
  module Languages
    # RiseUp supported languages with essential data
    # This data comes from the RiseUp platform language configuration
    SUPPORTED_LANGUAGES = [
      { shortname: 'BG', translationfile: 'bulgarian', culture: 'bg-BG' },
      { shortname: 'CH', translationfile: 'chinese', culture: 'zh-CN' },
      { shortname: 'HR', translationfile: 'croatian', culture: 'hr-HR' },
      { shortname: 'CZ', translationfile: 'czech', culture: 'cs-CZ' },
      { shortname: 'NL', translationfile: 'dutch', culture: 'nl-NL' },
      { shortname: 'EN', translationfile: 'english', culture: 'en-US' },
      { shortname: 'FR', translationfile: 'french', culture: 'fr-FR' },
      { shortname: 'DE', translationfile: 'german', culture: 'de-DE' },
      { shortname: 'GR', translationfile: 'greek', culture: 'el-GR' },
      { shortname: 'IL', translationfile: 'hebrew', culture: 'he-IL' },
      { shortname: 'HU', translationfile: 'hungarian', culture: 'hu-HU' },
      { shortname: 'IT', translationfile: 'italian', culture: 'it-IT' },
      { shortname: 'JP', translationfile: 'japanese', culture: 'ja-JP' },
      { shortname: 'KR', translationfile: 'korean', culture: 'ko-KR' },
      { shortname: 'LT', translationfile: 'lithuanian', culture: 'lt-LT' },
      { shortname: 'NO', translationfile: 'norwegian', culture: 'no-NO' },
      { shortname: 'PL', translationfile: 'polish', culture: 'pl-PL' },
      { shortname: 'PT', translationfile: 'portuguese', culture: 'pt-PT' },
      { shortname: 'RO', translationfile: 'romanian', culture: 'ro-RO' },
      { shortname: 'RU', translationfile: 'russian', culture: 'ru-RU' },
      { shortname: 'RS', translationfile: 'serbian', culture: 'sr-RS' },
      { shortname: 'SK', translationfile: 'slovak', culture: 'sk-SK' },
      { shortname: 'SI', translationfile: 'slovenian', culture: 'sl-SI' },
      { shortname: 'ES', translationfile: 'spanish', culture: 'es-ES' },
      { shortname: 'TH', translationfile: 'thai', culture: 'th-TH' },
      { shortname: 'TR', translationfile: 'turkish', culture: 'tr-TR' },
      { shortname: 'UA', translationfile: 'ukrainian', culture: 'uk-UA' },
      { shortname: 'VN', translationfile: 'vietnamese', culture: 'vi-VN' },
      { shortname: 'SA', translationfile: 'arabic', culture: 'ar-SA' }
    ].freeze

    # Helper methods for easy access
    class << self
      # Get language by culture code (e.g., 'fr-FR', 'en-US')
      def find_by_culture(culture)
        SUPPORTED_LANGUAGES.find { |lang| lang[:culture] == culture }
      end

      # Get language by shortname (e.g., 'FR', 'EN')
      def find_by_shortname(shortname)
        SUPPORTED_LANGUAGES.find { |lang| lang[:shortname] == shortname }
      end

      # Get language by translation file (e.g., 'french', 'english')
      def find_by_translation_file(translationfile)
        SUPPORTED_LANGUAGES.find { |lang| lang[:translationfile] == translationfile }
      end

      # Get all culture codes
      def all_cultures
        SUPPORTED_LANGUAGES.map { |lang| lang[:culture] }
      end

      # Get all shortnames
      def all_shortnames
        SUPPORTED_LANGUAGES.map { |lang| lang[:shortname] }
      end

      # Get all translation files
      def all_translation_files
        SUPPORTED_LANGUAGES.map { |lang| lang[:translationfile] }
      end

      # Get mapping of culture to translation file
      def culture_to_translation_file
        @culture_to_translation_file ||= SUPPORTED_LANGUAGES.each_with_object({}) do |lang, hash|
          hash[lang[:culture]] = lang[:translationfile]
        end
      end

      # Get mapping of shortname to translation file
      def shortname_to_translation_file
        @shortname_to_translation_file ||= SUPPORTED_LANGUAGES.each_with_object({}) do |lang, hash|
          hash[lang[:shortname]] = lang[:translationfile]
        end
      end

      # Get mapping for backward compatibility (extract locale from culture and map to translation file)
      def locale_to_translation_file
        @locale_to_translation_file ||= SUPPORTED_LANGUAGES.each_with_object({}) do |lang, hash|
          # Extract locale from culture (e.g., 'fr' from 'fr-FR', 'zh-CN' from 'zh-CN')
          locale = lang[:culture].split('-').first
          # Handle special cases where culture is the locale (like 'zh-CN', 'pt-BR')
          locale = lang[:culture] if ['zh-CN', 'pt-BR'].include?(lang[:culture])
          hash[locale] = lang[:translationfile]
        end
      end
    end
  end
end
