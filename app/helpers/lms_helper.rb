module LmsHelper
  BASE_LMS_PATH = 'https://app.360learning.com/'.freeze
  def pedagogical_space_path
    current_tenant.sso_active? ? sso_path : BASE_LMS_PATH
  end
end
