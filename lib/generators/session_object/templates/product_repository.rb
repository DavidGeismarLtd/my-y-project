module <%= @lms_name.classify %>
  module ProductRepository
    extend ActiveSupport::Concern
    included do
      scope :<%= @lms_name.underscore %>_organization_products_published_in_current_locale, lambda {
        ::Product
          .with_<%= @lms_name.underscore %>_<%= name.underscore %>
          .published_in_current_locale
      }

      scope :<%= @lms_name.underscore %>_product_credit_count, lambda { |organization|
                                                        Product
                                                          .select('products.*, COUNT(DISTINCT organization_credits.id)')
                                                          .joins(:<%= @lms_name.underscore %>_<%= name.underscore %>)
                                                          .joins("LEFT OUTER JOIN organization_credits ON organization_credits.product_id = products.id AND organization_credits.organization_id = \#{organization.id} AND organization_credits.status = 'valid'")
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
