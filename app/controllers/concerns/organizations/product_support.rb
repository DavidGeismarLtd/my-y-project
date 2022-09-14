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
      @product_credit_counts ||= products_published_in_current_locale
                                 .includes(:organization_credits)
                                 .each_with_object({}) do |product, hash|
        hash[product] = product
                        .organization_credits
                        .where(
                          organization_id: organization.id,
                          status: 'valid'
                        ).count
      end
    end
  end
end
