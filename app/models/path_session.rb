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
  include SessionSupport
  include Lms::PathSession
  belongs_to :path
  scope :available_seats, -> { self }

  # TO DO extract in module and harmonize throughout application
  def yunoo_title
    <<~YUNOO_TITLE
      Session - #{start_date.strftime('%d/%m/%Y')} \
      - #{end_date&.strftime('%d/%m/%Y')} \
      - #{path.lms_name}
    YUNOO_TITLE
  end
end
