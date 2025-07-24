# frozen_string_literal: true

class CustomerPolicy < AdministrationOnlyUpdatablePolicy


  def export?
    current_account_owner_or_manager?
  end
end
