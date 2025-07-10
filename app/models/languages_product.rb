# == Schema Information
#
# Table name: languages_products
#
#  id          :bigint           not null, primary key
#  language_id :bigint           not null
#  product_id  :bigint           not null
#
# Indexes
#
#  index_languages_products_on_language_id  (language_id)
#  index_languages_products_on_product_id   (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (language_id => languages.id)
#  fk_rails_...  (product_id => products.id)
#
class LanguagesProduct < ApplicationRecord
  belongs_to :product
  belongs_to :language
end
