# == Schema Information
#
# Table name: paths
#
#  id                :bigint           not null, primary key
#  default_lms_image :jsonb            not null
#  lms_data          :jsonb            not null
#  lms_name          :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint           not null
#  author_id         :bigint
#  lms_id            :string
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
  BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/path'
  SESSION_CLASS = 'PathSession'.freeze
  include Lms::Path
  include SessionableSupport
  has_many :path_sessions, dependent: :destroy

  # def open_for_registrations_session
  #   future_end_date_sessions
  # end
end
