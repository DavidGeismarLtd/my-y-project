module Organizations
  module ProductSupport
    extend ActiveSupport::Concern
    included do
      helper_method(
        :product_credit_counts,
        :products_published_in_current_locale
      )
    end

    def products_published_in_current_locale
      @products_published_in_current_locale ||= Product.published_in_current_locale
    end

    def product_credit_counts
      @product_credit_counts ||= Product.product_credit_count(organization)
    end
  end
end
