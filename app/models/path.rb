# == Schema Information
#
# Table name: paths
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  lms_name   :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  author_id  :bigint
#  lms_id     :string
#
# Indexes
#
#  index_paths_on_account_id  (account_id)
#  index_paths_on_author_id   (author_id)
#  index_paths_on_lms_data    (lms_data) USING gin
#  index_paths_on_lms_id      (lms_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Path < ApplicationRecord
  include Lms::Path
  include PathProgramCommonSupport
  has_many :path_sessions, dependent: :destroy
  has_many :available_path_sessions_with_future_start_date, lambda {
    future_start_date
  }, class_name: 'PathSession'

  has_many :sessions_with_future_end_date, lambda {
    future_end_date
  }, class_name: 'PathSession'

  def open_for_registrations_session
    sessions_with_future_end_date
  end
end
