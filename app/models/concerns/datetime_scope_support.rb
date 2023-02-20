module DatetimeScopeSupport
  extend ActiveSupport::Concern
  included do
    scope :order_by_start_date_asc, lambda {
                                      order("three_sixty_learning_#{self.class.to_s.split('::')[-2].underscore.pluralize}.start_date ASC")
                                    }
    scope :future_start_date, lambda {
                                where("three_sixty_learning_#{self.class.to_s.split('::')[-2].underscore.pluralize}.start_date > ?", Time.now)
                              }
    scope :future_end_date, lambda {
                              where("three_sixty_learning_#{self.class.to_s.split('::')[-2].underscore.pluralize}.end_date" => nil).or(
                                where("three_sixty_learning_#{self.class.to_s.split('::')[-2].underscore.pluralize}.end_date > ?", Time.now)
                              )
                            }
    scope :start_date_passed, lambda {
                                where("three_sixty_learning_#{self.class.to_s.split('::')[-2].underscore.pluralize}.start_date < ?", Time.now)
                              }
  end
end
