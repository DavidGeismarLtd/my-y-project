# frozen_string_literal: true

class InvoicePolicy < AdministrationPolicy
  def update?
    false
  end

  def edit?
    false
  end

  def new?
    false
  end

  def create?
    false
  end
end
