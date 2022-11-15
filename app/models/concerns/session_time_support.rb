module SessionTimeSupport
  extend ActiveSupport::Concern

  included do
    scope :ordered_by_start_date, -> { order("lms_data ->'startDate' ASC".arel_sql) }
    scope :future_start_date, -> { where('(lms_data::jsonb->> ?) > ?', 'startDate', Time.now) }
    scope :future_end_date, -> { where('(lms_data::jsonb->> ?) > ?', 'endDate', Time.now) }
    scope :order_by_start_date_asc, -> { order(Arel.sql("lms_data->>'startDate'").asc) }
    scope :passed, -> { where('(lms_data::jsonb->> ?) < ?', 'startDate', Time.now) }
  end
end
