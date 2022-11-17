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
      @products_published_in_current_locale ||= Product
                                                .joins(program: :available_sessions_with_future_end_date)
                                                .published_in_current_locale.uniq +
                                                Product
                                                .joins(path: :available_path_sessions_with_future_start_date)
                                                .published_in_current_locale.uniq
    end

    def product_credit_counts
      @product_credit_counts ||= Product.product_credit_count(organization)
    end
  end
end
