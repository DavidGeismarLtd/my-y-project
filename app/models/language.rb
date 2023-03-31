# == Schema Information
#
# Table name: languages
#
#  id         :bigint           not null, primary key
#  code       :string
#  name       :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_languages_on_code  (code) UNIQUE
#  index_languages_on_slug  (slug) UNIQUE
#
class Language < ApplicationRecord
  # constants
  SUPPORTED = %w[fr en de es it pl]
  ASSOCIATED_COUNTRIES = {
    'fr' => 'fr',
    'en' => 'gb',
    'de' => 'de',
    'es' => 'es',
    'it' => 'it',
    'ru' => 'ru',
    'pt' => 'pt',
    'nl' => 'nl',
    'pl' => 'pl',
    'ja' => 'jp',
    'ko' => 'kr',
    'tr' => 'tr',
    'zh-CN' => 'cn'

  }
  extend FriendlyId
  include LanguageRepository
  # associations
  has_many :global_configs_languages
  has_many :languages_products, dependent: :destroy
  has_many :products, through: :languages_products
  has_many :global_configs, through: :global_configs_languages
  # validations
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true
  friendly_id :code, use: :slugged

  after_save :reset_cache

  def associated_country_code
    ASSOCIATED_COUNTRIES[code]
  end

  private

  def reset_cache
    Rails.cache.delete_matched('*languages/*')
    Rails.cache.delete_matched("#{account_id}/*filter_product/all")
  end
end
