module ThreeSixtyLearning
  module ProductRepository
    extend ActiveSupport::Concern
    included do
      scope :three_sixty_learning_organization_products_published_in_current_locale, lambda {
        ::Product
          .with_paths_or_programs_with_future_end_date_sessions
          .published_in_current_locale
      }

      scope :three_sixty_learning_product_credit_count, lambda { |organization|
                                                          Product
                                                            .select('products.*, COUNT(DISTINCT organization_credits.id)')
                                                            .with_paths_or_programs_with_future_end_date_sessions
                                                            .joins("LEFT OUTER JOIN organization_credits ON organization_credits.product_id = products.id AND organization_credits.organization_id = #{organization.id} AND organization_credits.status = 'valid'")
                                                            .published_in_current_locale
                                                            .group(:'products.id')
                                                            .map do |p|
                                                            p.valid_credits_count = p.count
                                                            p
                                                          end
                                                        }
    end
  end
end
