module LmsHelper
  BASE_LMS_PATH = 'https://app.360learning.com/'.freeze
  def pedagogical_space_path(opts = {})
    current_tenant.sso_active? ? sso_path(lms_session_id: opts[:lms_session_id]) : BASE_LMS_PATH
  end
end
