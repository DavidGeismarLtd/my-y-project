# frozen_string_literal: true

class EditableFieldPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def update?
    user.super_admin? || (@user.admin? && @user.account == @record.account)
  end
end
