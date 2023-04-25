module DatetimeScopeSupport
  extend ActiveSupport::Concern
  included do
    scope :order_by_start_date_asc, lambda {
                                      order("#{self.class.to_s.split('::').first(2).map(&:underscore).join('_').pluralize}.start_date ASC")
                                    }
    scope :future_start_date, lambda {
                                where("#{self.class.to_s.split('::').first(2).map(&:underscore).join('_').pluralize}.start_date > ?", Time.now)
                              }
    scope :future_end_date, lambda {
                              where("#{self.class.to_s.split('::').first(2).map(&:underscore).join('_').pluralize}.end_date" => nil).or(
                                where("#{self.class.to_s.split('::').first(2).map(&:underscore).join('_').pluralize}.end_date > ?", Time.now)
                              )
                            }
    scope :start_date_passed, lambda {
                                where("#{self.class.to_s.split('::').first(2).map(&:underscore).join('_').pluralize}.start_date < ?", Time.now)
                              }
  end
end
