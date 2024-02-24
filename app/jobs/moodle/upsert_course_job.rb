module Moodle
  class UpsertCourseJob < ApplicationJob
    queue_as :default
    sidekiq_options retry: false

    def perform(moodle_course, account_id)
      account = Account.find(account_id)
      Moodle::UpsertCourseService.call(moodle_course, account)
    end
  end
end
