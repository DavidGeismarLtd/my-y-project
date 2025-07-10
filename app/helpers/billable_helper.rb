module BillableHelper
  def current_billable
    return unless current_user

    return if current_user.admin?

    if current_user.respond_to?(:organization)
      current_user.organization
    else
      current_user
    end
  end
end
