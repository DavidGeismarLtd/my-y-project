# frozen_string_literal: true

class LearningItemsSkillPolicy < ApplicationPolicy
  def edit?
    @user.manager? && @user.account == ActsAsTenant.current_tenant
  end

  def update?
    @user.manager? && @user.account == ActsAsTenant.current_tenant
  end
end
