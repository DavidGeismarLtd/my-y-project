module ProgramSupport
  module ProductSupport
    extend ActiveSupport::Concern

    included do
      has_many :sessions_with_future_end_date, -> { future_end_date }, class_name: 'Session'
    end

    def price
      active_product&.price || 'NA'
    end

    def price_cents
      active_product&.price_cents || 'NA'
    end
  end
end
