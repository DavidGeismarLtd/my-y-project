# == Schema Information
#
# Table name: languages_programs
#
#  id          :bigint           not null, primary key
#  language_id :bigint           not null
#  program_id  :bigint           not null
#
# Indexes
#
#  index_languages_programs_on_language_id  (language_id)
#  index_languages_programs_on_program_id   (program_id)
#
# Foreign Keys
#
#  fk_rails_...  (language_id => languages.id)
#  fk_rails_...  (program_id => programs.id)
#
class LanguagesProgram < ApplicationRecord
  belongs_to :program
  belongs_to :language
end
