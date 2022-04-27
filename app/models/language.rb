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
  extend FriendlyId
  has_many :global_configs_languages
  has_many :global_configs, through: :global_configs_languages
  SUPPORTED = %w[fr en de es it ru pt nl pl ch ja ko tr zh-CN]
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
  has_many :programs, through: :languages_programs
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true
  friendly_id :code, use: :slugged
  scope(:in_published_products, ->(tenant) { where(id: language_in_published_product_ids(tenant)) })

  def self.language_in_published_product_ids(tenant)
    ActiveRecord::Base.connection.execute(
      "SELECT languages_products.language_id,
       count(*) FROM languages_products INNER JOIN
       products ON languages_products.product_id=products.id
       WHERE products.publication_status IN ('published') AND products.account_id = #{tenant.id}
       GROUP BY language_id ORDER BY count DESC".squish
    ).to_a.map { |record| record['language_id'] }
  end

  def associated_country_code
    ASSOCIATED_COUNTRIES[code]
  end
end
