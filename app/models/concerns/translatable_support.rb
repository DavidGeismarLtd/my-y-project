module TranslatableSupport
  extend ActiveSupport::Concern
  included do
    extend Mobility
  end

  class_methods do
    def fallback_config
      config = {}
      Language::SUPPORTED.each do |code|
        config[code.to_sym] = ActsAsTenant.current_tenant.default_locale.to_sym
      end
      config
    end
  end
end
