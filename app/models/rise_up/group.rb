# == Schema Information
#
# Table name: rise_up_groups
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string           not null
#
# Indexes
#
#  index_rise_up_groups_on_account_id             (account_id)
#  index_rise_up_groups_on_lms_data               (lms_data) USING gin
#  index_rise_up_groups_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_rise_up_groups_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module RiseUp
  class Group < ApplicationRecord
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::LearningItemSupport
    include Lms::RiseUp::Group
    # include SessionableSupport
    store_accessor :lms_data, :name
    has_many :group_items, dependent: :destroy, class_name: 'RiseUp::GroupItem', inverse_of: :group

    def sessionable?
      false
    end

    def short_yunoo_title
      name.truncate(69)
    end

    def to_param
      # the expression (id && id.to_s) is the original active record implementation
      ::FriendlyId::Disabler.disabled? ? id&.to_s : super
    end
  end
end
