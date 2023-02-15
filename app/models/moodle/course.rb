# == Schema Information
#
# Table name: moodle_courses
#
#  id          :bigint           not null, primary key
#  lms_data    :jsonb            not null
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
    include Tenantable
    self.table_name = 'moodle_courses'
    validates :lms_id, uniqueness: { scope: :account_id }
    # lms_data accessors

    def sessionable?
      false
    end
  end
end
