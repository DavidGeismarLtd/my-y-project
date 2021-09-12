# frozen_string_literal: true

SuperAdminDashboardPolicy = Struct.new(:user, :dashboard) do
  def index?
    user.super_admin?
  end

  def edit?
    user.super_admin?
  end

  def update?
    user.super_admin?
  end

  def masquerade?
    user.super_admin?
  end

  def reinvite?
    user.super_admin?
  end
end
