module Organizations
  module ProductSupport
    extend ActiveSupport::Concern
    included do
      helper_method(
        :products_available_for_registrations
      )
    end

    def products_available_for_registrations
      return product_credit_counts if organization.management_mode_buy?

      products_published_in_current_locale
    end

    private

    def products_published_in_current_locale
      @products_published_in_current_locale ||= begin
        products = ::Product.organization_products_published_in_current_locale(ActsAsTenant.current_tenant)

        # Order products with valid organization credits first
        # This ensures that products for which the organization has valid credits
        # appear at the top of the list, making them more visible to users
        products_with_credits = products
          .left_joins(:organization_credits)
          .where(
            'organization_credits.id IS NULL OR ' \
            '(organization_credits.organization_id = ? AND organization_credits.status = ?)',
            organization.id, 'valid'
          )
          .group('products.id')
          .order(
            ActiveRecord::Base.sanitize_sql_array([
              'COUNT(CASE WHEN organization_credits.organization_id = ? AND organization_credits.status = ? THEN 1 END) DESC',
              organization.id, 'valid'
            ])
          )

        products_with_credits
      end
    end

    def product_credit_counts
      @product_credit_counts ||= ::Product.product_credit_count(organization)
    end
  end
end
