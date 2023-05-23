# frozen_string_literal: true

# To check
class EnterpriseFeaturesPolicy < ApplicationPolicy
  %i[new create edit show update destroy index export].each do |method|
    define_method("#{method}?") do
      return false unless enterprise_features_activated_for_tenant
    end
  end
end
