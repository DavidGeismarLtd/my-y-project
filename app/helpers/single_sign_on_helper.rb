module SingleSignOnHelper
  def show_sso_button(user)
    return false if user.guest && Customer.where(lms_email: user.lms_email).count > 1

    true
  end
end
