# frozen_string_literal: true

class MobilityStringTranslationPolicy < ApplicationPolicy
  %i[
    new?
    update?
    create?
    destroy?
    show?
    edit?
  ].each do |action|
    define_method(action) { true }
  end
end
