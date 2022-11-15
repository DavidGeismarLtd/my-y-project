module DatetimeScopeSupport
  extend ActiveSupport::Concern
  included do
    scope :order_by_start_date_asc, -> { order('start_date ASC') }
    scope :future_start_date, -> { where('start_date > ?', Time.now) }
    scope :future_end_date, -> { where('end_date > ?', Time.now) }
    scope :start_date_passed, -> { where('start_date < ?', Time.now) }
  end
end
