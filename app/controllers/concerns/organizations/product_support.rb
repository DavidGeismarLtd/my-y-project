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
      @products_published_in_current_locale ||= ::Product.organization_products_published_in_current_locale(ActsAsTenant.current_tenant)
    end

    def product_credit_counts
      @product_credit_counts ||= ::Product.product_credit_count(organization)
    end
  end
end
