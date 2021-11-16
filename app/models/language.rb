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
  has_many :programs, through: :languages_programs
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true
  ASSOCIATED_COUNTRIES = {
    'fr' => 'FR',
    'en' => 'GB',
    'de' => 'DE',
    'es' => 'ES',
    'it' => 'IT',
    'ru' => 'RU',
    'pt' => 'PT'
  }

  def associated_country
    ASSOCIATED_COUNTRIES[code]
  end
end
