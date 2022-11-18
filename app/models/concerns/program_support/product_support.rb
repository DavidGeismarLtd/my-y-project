module ProgramSupport
  module ProductSupport
    extend ActiveSupport::Concern

    included do
      has_many :future_end_date_sessions, -> { future_end_date }, class_name: 'Session'
    end

    def price
      product&.price || 'NA'
    end

    def price_cents
      product&.price_cents || 'NA'
    end
  end
end
