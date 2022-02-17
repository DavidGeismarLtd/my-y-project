module ProgramSupport
  module ProductSupport
    extend ActiveSupport::Concern

    included do
      has_many :sessions_with_future_end_date_with_products, -> { future_end_date_with_products }, class_name: 'Session'
      has_many :sessions_with_future_end_date_without_products, lambda {
                                                                  future_end_date_without_products
                                                                }, class_name: 'Session'
    end

    def price
      active_product&.price || 'NA'
    end

    def price_cents
      active_product&.price_cents || 'NA'
    end

    def max_price
      max_price_session = future_end_date_session_ordered_by_price_asc.last
      max_price_session.present? ? max_price_session.products.last.price : price
    end

    def starting_price
      min_price_session = future_end_date_session_ordered_by_price_asc.first
      min_price_session.present? ? min_price_session.products.for_sale.last.price : price
    end
  end
end
