module BillableHelper
  def current_billable
    return unless current_user

    return if current_user.admin?

    current_user.organization || current_user
  end
end
