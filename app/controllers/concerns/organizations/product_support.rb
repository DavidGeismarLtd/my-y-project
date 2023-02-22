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
      case ActsAsTenant.current_tenant.lms_type
      when 'three_sixty_learning'
        @products_published_in_current_locale ||= ::Product
                                                  .with_paths_or_programs_with_future_end_date_sessions
                                                  .published_in_current_locale
      when 'moodle'
        @products_published_in_current_locale ||= ::Product
                                                  .joins(:moodle_course)
                                                  .published_in_current_locale
      end
    end

    def product_credit_counts
      case ActsAsTenant.current_tenant.lms_type
      when 'three_sixty_learning'
        @product_credit_counts ||= ::Product.product_credit_count(organization)
      when 'moodle'
        @product_credit_counts ||= ::Product.product_credit_count_moodle(organization)
      end
    end
  end
end
