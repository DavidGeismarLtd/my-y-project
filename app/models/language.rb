# == Schema Information
#
# Table name: languages
#
#  id         :bigint           not null, primary key
#  code       :string
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Language < ApplicationRecord
  ASSOCIATED_COUNTRIES = {
    'fr' => 'FR',
    'en' => 'GB',
    'de' => 'DE',
    'es' => 'ES',
    'it' => 'IT',
    'ru' => 'RU',
    'pt' => 'PT',
    'nl' => 'NL'
  }
  has_many :programs, through: :languages_programs
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true
  scope(:in_published_programs, ->(tenant) { where(id: language_in_published_program_ids(tenant)) })

  def self.language_in_published_program_ids(tenant)
    ActiveRecord::Base.connection.execute(
      "SELECT languages_programs.language_id,
       count(*) FROM languages_programs INNER JOIN
       programs ON languages_programs.program_id=programs.id
       WHERE programs.publication_status IN ('published') AND programs.account_id = #{tenant.id}
       GROUP BY language_id ORDER BY count DESC".squish
    ).to_a.map { |record| record['language_id'] }
  end

  def associated_country_code
    ASSOCIATED_COUNTRIES[code]
  end
end
