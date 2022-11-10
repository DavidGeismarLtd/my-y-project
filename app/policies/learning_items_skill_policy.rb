# frozen_string_literal: true

class LearningItemsSkillPolicy < ApplicationPolicy
  def edit?
    @user.admin? && @user.account == ActsAsTenant.current_tenant
  end

  def update?
    @user.admin? && @user.account == ActsAsTenant.current_tenant
  end
end
