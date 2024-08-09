# == Schema Information
#
# Table name: moodle_tenants
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_moodle_tenants_on_account_id             (account_id)
#  index_moodle_tenants_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_moodle_tenants_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module Moodle
  class Tenant < ApplicationRecord
    include Tenantable
    include Lms::Moodle::Tenant

    validates :lms_id, uniqueness: { scope: :account_id }

    def has_image_from_lms?
      false
    end

    def sessionable?
      false
    end

    def has_course_content?
      false
    end

    def short_yunoo_title
      lms_name
    end
  end
end
