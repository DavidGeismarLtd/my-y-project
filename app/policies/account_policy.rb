# frozen_string_literal: true

class AccountPolicy < ApplicationPolicy
  include MasqueradeSharedPolicy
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
