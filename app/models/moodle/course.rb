# == Schema Information
#
# Table name: moodle_courses
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lifecycle             :string           default("live")
#  lms_data              :jsonb            not null
#  lms_name              :string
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
    include Lms::Moodle::Course
    include LearningItemSupport
    include SessionSupport
    store_accessor :lms_data, :lang, :enddate, :summary, :idnumber, :shortname, :displayname, :startdate
    # lms_data accessors

    # associations
    has_many :sections, class_name: 'Moodle::Section', dependent: :destroy, foreign_key: 'course_id'

    def sessionable?
      false
    end

    # TODO: extract in concern for all productable ?
    def default_lms_image
      {}
    end
  end
end
