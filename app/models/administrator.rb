# frozen_string_literal: true

# administrator class
class Administrator < User
  MAX_PER_ACCOUNT = 3
  MAX_PER_ACCOUNT_TEST = 10
  validates_with AdminValidator
  validate :only_email_and_max_num_admins, on: [:create_via_admin_dashboard]

  def only_email_and_max_num_admins
    # removes all errors except the given keys.
    # so if you want to check email and max_num_admins
    errors.slice!(
      :email,
      :max_num_admins
    )
  end
end
