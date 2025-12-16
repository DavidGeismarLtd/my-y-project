# == Schema Information
#
# Table name: languages
#
#  id         :bigint           not null, primary key
#  code       :string           not null
#  name       :string           not null
#  rtl        :boolean          default(FALSE), not null
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_languages_on_code  (code) UNIQUE
#  index_languages_on_name  (name) UNIQUE
#  index_languages_on_slug  (slug) UNIQUE
#

class Language < ApplicationRecord
  # constants
  SUPPORTED = %w[fr fr-FR en en-GB en-US ar ar-SA de de-DE es es-ES it it-IT pl pl-PL]

  RISE_UP_LOCALE_CODES = [
    'en-US',
    'en-GB',
    'fr-FR',
    'fr-BE',
    'es-ES',
    'de-DE',
    'he-IL',
    'it-IT',
    'ja-JP',
    'ko-KR',
    'zh-CN',
    'hi-IN',
    'pt-BR',
    'nl-NL',
    'uk-UA',
    'ru-RU',
    'ar-SA'
  ].freeze

  ASSOCIATED_COUNTRIES = {
    'fr' => 'fr',
    'en-GB' => 'gb',
    'en-US' => 'us',
    'en' => 'gb',
    'de' => 'de',
    'de-DE' => 'de',
    'es' => 'es',
    'es-ES' => 'es',
    'it' => 'it',
    'it-IT' => 'it',
    'ru' => 'ru',
    'pt' => 'pt',
    'nl' => 'nl',
    'pl' => 'pl',
    'pl-PL' => 'pl',
    'ja' => 'jp',
    'ko' => 'kr',
    'tr' => 'tr',
    'zh-CN' => 'cn',
    'ar' => 'sa',
    'ar-SA' => 'sa'
  }

  extend FriendlyId
  include LanguageRepository
  # associations
  has_many :accounts_languages, dependent: :destroy
  has_many :languages_products, dependent: :destroy
  has_many :products, through: :languages_products
  has_many :accounts, through: :accounts_languages
  # validations
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true
  validates :slug, uniqueness: true

  friendly_id :code, use: :slugged

  after_save :reset_cache

  def self.rise_up_has_transllations_for_language?(translations, language_code)
    translations.any? do |translation|
      lang = translation["language"]
      lang == language_code || lang.start_with?("#{language_code}-")
    end
  end

  def associated_country_code
    ASSOCIATED_COUNTRIES[code]
  end

  def rtl?
    rtl
  end

  def text_direction
    rtl? ? 'rtl' : 'ltr'
  end

  def self.rtl_languages
    where(rtl: true)
  end

  private

  def reset_cache
    Rails.cache.delete_matched('*languages/*')
  end
end
