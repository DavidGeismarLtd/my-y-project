# == Schema Information
#
# Table name: yunoo_courses
#
#  id                  :bigint           not null, primary key
#  duration_in_minutes :integer
#  identifier          :string           not null
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#
# Indexes
#
#  index_courses_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_yunoo_courses_on_account_id           (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module Yunoo
  class Course < ApplicationRecord
    include IdentifierSupport
    self.table_name = 'yunoo_courses'
    include Tenantable

    validates_with EmbeddedVideoValidator

    translates :description, type: :text
    translates :embeddable_url, :yunoo_title, :preview_video_url, type: :string

    def sessionable?
      false
    end

    def has_course_content?
      false
    end
  end
end
