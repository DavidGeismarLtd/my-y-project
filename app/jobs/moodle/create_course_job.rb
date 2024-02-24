module Moodle
  class CreateCourseJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(moodle_course, account_id)
      account = Account.find(account_id)
      Moodle::CreateCourseService.call(moodle_course, account)
    end
  end
end
