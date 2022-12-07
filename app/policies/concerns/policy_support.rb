module PolicySupport
  extend ActiveSupport::Concern
  # FIXME: replace by accout_manager?
  # FIXME should be named current_account_mananger? to be accurate
  # or manager_of_current_account? to be even clearer
  def is_account_manager?
    if @record.is_a?(Class) || @record.is_a?(Symbol)
      (@user.manager? || @user.account_owner?) && @user.account == ActsAsTenant.current_tenant
    else
      @user && (@user.manager? || @user.account_owner?) && @user.account == @record.account
    end
  end

  def is_super_admin?
    @user.super_admin?
  end
end
