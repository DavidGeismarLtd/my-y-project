# frozen_string_literal: true

# black list approach
# base policy
class ApplicationPolicy
  include PolicySupport
  attr_reader :user, :record

  # we blacklist everything by default
  %i[
    new?
    update?
    create?
    show?
    destroy?
    index?
    edit?
  ].each do |action|
    define_method(action) { false }
  end
end
