# == Schema Information
#
# Table name: mobility_text_translations
#
#  id                :bigint           not null, primary key
#  key               :string           not null
#  locale            :string           not null
#  translatable_type :string
#  value             :text
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  translatable_id   :bigint
#
# Indexes
#
#  index_mobility_text_translations_on_keys                    (translatable_id,translatable_type,locale,key) UNIQUE
#  index_mobility_text_translations_on_translatable_attribute  (translatable_id,translatable_type,key)
#
class MobilityStringTranslation < ApplicationRecord
  belongs_to :translatable, polymorphic: true
end
