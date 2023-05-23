class AdministrationOnlyUpdatableWithoutAclCheckPolicy < AdministrationOnlyUpdatablePolicy
  %i[edit show update index].each do |method|
    define_method("#{method}?") do
      current_account_owner_or_manager?
    end
  end
end
