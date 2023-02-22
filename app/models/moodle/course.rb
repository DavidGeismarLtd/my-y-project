# == Schema Information
#
# Table name: moodle_courses
#
#  id          :bigint           not null, primary key
#  end_date    :datetime
#  lms_data    :jsonb            not null
#  start_date  :datetime
#  yunoo_title :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#  lms_id      :string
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
    # TODO: CHECK IF SESSION_SUPPORT SHOULD BE INCLUDED
    include Tenantable
    validates :lms_id, uniqueness: { scope: :account_id }
    store_accessor :lms_data, :lang, :enddate, :summary, :idnumber, :shortname, :displayname, :startdate
    # lms_data accessors

    scope :order_by_start_date_asc, lambda {
                                      order('moodle_courses.start_date ASC')
                                    }
    scope :future_start_date, lambda {
                                where('moodle_courses.start_date > ?', Time.now)
                              }
    scope :future_end_date, lambda {
                              where('moodle_courses.end_date' => nil).or(
                                where('moodle_courses.end_date > ?', Time.now)
                              )
                            }
    scope :start_date_passed, lambda {
                                where('moodle_courses.start_date < ?', Time.now)
                              }

    def sessionable?
      false
    end
  end
end
