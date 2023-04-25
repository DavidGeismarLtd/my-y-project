# frozen_string_literal: true

class AccountPolicy < ApplicationPolicy
  %i[
    new?
    update?
    create?
    destroy?
    show?
    index?
    edit?
  ].each do |action|
    define_method(action) { super_admin? }
  end
end
