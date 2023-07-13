module ProductRecommendationsSupport
  extend ActiveSupport::Concern
  included do
    include LazyIds
    has_many :recommendable_products_recommended_products, foreign_key: :recommendable_product_id
    has_many :recommended_products, through: :recommendable_products_recommended_products
    # check lib LazyIds
    lazy_ids :recommended_products
    # validate :validate_recommended_products_publication_locales
  end

  def validate_recommended_products_publication_locales
    return if recommended_products.blank?

    recommended_products.each do |recommended_product|
      reco_published_in = recommended_product.published_in_langs
      if published_in_langs.all? { |locale| reco_published_in.include?(locale) }
        errors.add(:recommended_products,
                   "#{recommended_product.slug} is only published in #{reco_published_in} and cannot be used as recommendation")
      end
    end
  end
end
