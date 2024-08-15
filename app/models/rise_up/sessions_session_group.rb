# == Schema Information
#
# Table name: rise_up_sessions_session_groups
#
#  id                       :bigint           not null, primary key
#  rise_up_session_group_id :bigint           not null
#  rise_up_session_id       :bigint           not null
#
# Indexes
#
#  index_rise_up_sessions_session_groups_on_rise_up_session_id  (rise_up_session_id)
#  index_rise_up_sessions_session_groups_on_session_group_id    (rise_up_session_group_id)
#  index_ru_sessions_sess_groups_on_sess_group_id_and_sess_id   (rise_up_session_group_id,rise_up_session_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (rise_up_session_group_id => rise_up_session_groups.id)
#  fk_rails_...  (rise_up_session_id => rise_up_sessions.id)
#
# SHOULD BE TENANTABLE
module RiseUp
  class SessionsSessionGroup < ApplicationRecord
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    # include SessionSupport
    belongs_to :session_group, foreign_key: 'rise_up_session_group_id', class_name: 'RiseUp::SessionGroup'
    belongs_to :session, foreign_key: 'rise_up_session_id', class_name: 'RiseUp::Session'
    validates :rise_up_session_id, presence: true, uniqueness: { scope: :rise_up_session_group_id }

    # include SessionableSupport
  end
end
