module BillableHelper
  def current_billable
    return unless current_user
    
    if current_user.organization
      current_user.organization
    else
      current_user
    end
  end
end
