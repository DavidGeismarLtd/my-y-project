# == Schema Information
#
# Table name: moodle_courses
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lms_data              :jsonb            not null
#  start_date            :datetime
#  yunoo_title           :string
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  lms_id                :string
#
# Indexes
#
#  index_moodle_courses_on_account_id             (account_id)
#  index_moodle_courses_on_lms_data               (lms_data) USING gin
#  index_moodle_courses_on_lms_id_and_account_id  (lms_id,account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module Moodle
  class Course < ApplicationRecord
    include LearningItemSupport
    include SessionSupport
    validates :lms_id, uniqueness: { scope: :account_id }
    store_accessor :lms_data, :lang, :enddate, :summary, :idnumber, :shortname, :displayname, :startdate
    # lms_data accessors

    def lms_name
      displayname
    end

    def sessionable?
      false
    end

    # TODO: extract in concern for all productable ?
    def default_lms_image
      {}
    end
  end
end
