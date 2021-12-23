module TranslatableSupport
  extend ActiveSupport::Concern
  included do
    extend Mobility
  end
  #
  # class_methods do
  #   # Should be stateless -> be careful with this method
  #   def fallback_config
  #     config = {}
  #     return config unless ActsAsTenant.current_tenant
  #
  #     Language::SUPPORTED.each do |code|
  #       config[code.to_sym] = ActsAsTenant.current_tenant.default_locale.to_sym
  #     end
  #     config
  #   end
  # end
end
