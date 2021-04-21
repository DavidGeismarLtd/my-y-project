module AdministratorHelper
  def is_account_owner?(resource)
    resource.is_a?(Administrator) && resource.ownable_account
  end
end
