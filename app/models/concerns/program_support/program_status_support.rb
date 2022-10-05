module ProgramSupport
  module ProgramStatusSupport
    extend ActiveSupport::Concern
    # a program is flagged as upcoming if it's status is upcoming
    # or it is published but has no products associated directly
    # or via a future sessions
    def upcoming?
      sessions_with_future_end_date.empty?
    end
  end
end
