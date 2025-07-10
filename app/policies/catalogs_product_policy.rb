class CatalogsProductPolicy < AdministrationPolicy
  def show?
    false
  end

  def edit?
    false
  end

  def update?
    false
  end
end
