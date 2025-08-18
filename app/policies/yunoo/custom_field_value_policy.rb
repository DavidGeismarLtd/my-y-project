module Yunoo
  class CustomFieldValuePolicy
    %w[
      edit?
      update?
      destroy?
      index?
    ].each do |method|
      define_method(method) do
        super() && current_account_owner_or_manager?
      end
    end
  end
end
