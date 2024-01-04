# == Schema Information
#
# Table name: yunoo_courses
#
#  id                  :bigint           not null, primary key
#  description         :text
#  duration_in_minutes :integer
#  identifier          :string
#  name                :string
#  video_url           :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  account_id          :bigint           not null
#
# Indexes
#
#  index_yunoo_courses_on_account_id  (account_id)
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

    translates :description, type: :text
    translates :embeddable_url, :yunoo_title, :preview_video_url, type: :string
  end
end
