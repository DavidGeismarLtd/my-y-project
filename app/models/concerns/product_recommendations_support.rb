module ProductRecommendationsSupport
  extend ActiveSupport::Concern
  included do
    include LazyIds
    has_many :recommendable_products_recommended_products, foreign_key: :recommendable_product_id
    has_many :recommended_products, through: :recommendable_products_recommended_products
    # check lib LazyIds
    lazy_ids :recommended_products
    validate :recommended_products_published_in_at_least_one_locale
  end

  def recommended_products_published_in_at_least_one_locale
    return if recommended_products.blank?

    recommended_products.each do |recommended_product|
      next if recommended_product.is_published

      errors.add(:recommended_products,
                 "#{recommended_product.slug} should be at least published in one locale")
    end
  end
end
