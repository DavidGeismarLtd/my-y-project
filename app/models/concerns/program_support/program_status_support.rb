module ProgramSupport
  module ProgramStatusSupport
    extend ActiveSupport::Concern
    # a program is flagged as upcoming if it's status is upcoming
    # or it is published but has no products associated directly
    # or via a future sessions
    def upcoming?
      publication_status_upcoming? ||
        published_with_no_direct_product_or_future_sessions_with_product
    end

    def selectable?
      publication_status_published? &&
        session_subscription_mode_selectable? &&
        has_direct_product_or_future_sessions_with_product?
    end

    def published_with_no_direct_product_or_future_sessions_with_product
      publication_status_published? && !has_direct_product_or_future_sessions_with_product?
    end
  end
end
