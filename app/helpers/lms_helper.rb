module LmsHelper
  BASE_LMS_PATH = 'https://app.360learning.com/'.freeze
  def pedagogical_space_path
    current_tenant.sso_active? ? sso_path : BASE_LMS_PATH
  end

  def email_alias(user)
    alias_key = "+#{user.account.name.gsub(/[^0-9A-Za-z]/, '')&.downcase}"
    email_parts = user.email.split('@')
    "#{email_parts[0]}#{alias_key}@#{email_parts[1]}"
  end
end
