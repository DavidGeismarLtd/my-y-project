class ApplicationPolicy
  attr_reader :administrator, :record

  def initialize(administrator, record)
    @administrator = administrator
    @record = record
  end

  def administrate?
    @administrator.class == Administrator
  end

  class Scope
    attr_reader :administrator, :scope

    def initialize(administrator, scope)
      @administrator = administrator
      @scope = scope
    end

    def resolve
      scope.all
    end
  end
end
