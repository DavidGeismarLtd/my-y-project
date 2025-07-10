# == Schema Information
#
# Table name: recommendable_products_recommended_products
#
#  id                       :bigint           not null, primary key
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  recommendable_product_id :integer          not null
#  recommended_product_id   :integer          not null
#
# Indexes
#
#  recommendable_recommended_products  (recommendable_product_id,recommended_product_id) UNIQUE
#
class RecommendableProductsRecommendedProduct < ApplicationRecord
  belongs_to :recommended_product, class_name: 'Product'
  belongs_to :recommendable_product, class_name: 'Product'
end
