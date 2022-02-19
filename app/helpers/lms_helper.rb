module LmsHelper
  BASE_LMS_PATH = 'https://app.360learning.com/'.freeze
  def pedagogical_space_path(opts = {})
    current_tenant.sso_active? ? sso_path(lms_learning_item_global_id: opts[:lms_learning_item_global_id]) : BASE_LMS_PATH
  end
end
