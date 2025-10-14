module RiseUp
  module ProductRepository
    extend ActiveSupport::Concern
    included do
      scope :rise_up_organization_products_published_in_current_locale, lambda {
        ::Product
          .joins(:rise_up_training)
          .published_in_current_locale
      }

      scope :rise_up_product_credit_count, lambda { |organization|
                                             organization.products
                                                         .select('products.*, COUNT(DISTINCT organization_credits.id)')
                                                         #  .joins(:rise_up_training)
                                                         .joins("LEFT OUTER JOIN organization_credits ON organization_credits.product_id = products.id AND organization_credits.organization_id = #{organization.id} AND organization_credits.status = 'valid'")
                                                         .published_in_current_locale
                                                         .group(:'products.id')
                                                         .order(Arel.sql('COUNT(DISTINCT organization_credits.id) DESC'))
                                                         .map do |p|
                                               p.valid_credits_count = p.count
                                               p
                                             end
                                           }
    end
  end
end
