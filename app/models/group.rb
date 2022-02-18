# == Schema Information
#
# Table name: groups
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_groups_on_account_id  (account_id)
#  index_groups_on_lms_data    (lms_data) USING gin
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Group < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  include Lms::Group
  store_accessor :lms_data, :name, :_id, :parent, :public

  translates :description, :goals, type: :text, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }
  translates :headline, :yunoo_title, type: :string, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }
end
