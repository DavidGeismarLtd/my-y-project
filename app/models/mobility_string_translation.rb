# == Schema Information
#
# Table name: mobility_string_translations
#
#  id                :bigint           not null, primary key
#  key               :string           not null
#  locale            :string           not null
#  translatable_type :string
#  value             :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  translatable_id   :bigint
#
# Indexes
#
#  index_mobility_string_translations_on_keys                    (translatable_id,translatable_type,locale,key) UNIQUE
#  index_mobility_string_translations_on_query_keys              (translatable_type,key,value,locale)
#  index_mobility_string_translations_on_translatable_attribute  (translatable_id,translatable_type,key)
#
class MobilityStringTranslation < ApplicationRecord
  belongs_to :translatable, polymorphic: true
end
