# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  include MasqueradeSharedPolicy

  %i[
    new?
    update?
    create?
    destroy?
    show?
    index?
    edit?
    masquerade_login?
  ].each do |action|
    define_method(action) { super_admin? }
  end
end
