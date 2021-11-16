class LanguagePolicy < ApplicationPolicy
  def create?
    false
  end

  def update?
    false
  end

  def edit?
    false
  end

  def show?
    true
  end

  def new?
    false
  end

  def destroy?
    false
  end
end
