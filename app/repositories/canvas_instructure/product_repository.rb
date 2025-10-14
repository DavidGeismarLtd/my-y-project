module CanvasInstructure
  module ProductRepository
    extend ActiveSupport::Concern
    included do
      scope :canvas_instructure_organization_products_published_in_current_locale, lambda {
        ::Product
          .with_canvas_instructure_course
          .published_in_current_locale
      }

      scope :canvas_instructure_product_credit_count, lambda { |organization|
                                                        Product
                                                          .select('products.*, COUNT(DISTINCT organization_credits.id)')
                                                          .joins(:canvas_instructure_course)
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
