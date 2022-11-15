# == Schema Information
#
# Table name: path_sessions
#
#  id         :bigint           not null, primary key
#  end_date   :datetime
#  lms_data   :jsonb            not null
#  lms_name   :string
#  start_date :datetime
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#  path_id    :bigint           not null
#
# Indexes
#
#  index_path_sessions_on_account_id  (account_id)
#  index_path_sessions_on_lms_data    (lms_data) USING gin
#  index_path_sessions_on_lms_id      (lms_id) UNIQUE
#  index_path_sessions_on_path_id     (path_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (path_id => paths.id)
#
class PathSession < ApplicationRecord
  include SessionTimeSupport
  store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit, :name
  include Lms::PathSession
  belongs_to :path
  acts_as_tenant(:account)
  belongs_to :account

  def details
    ''
  end

  def available_seats_count
    nil
  end
end
