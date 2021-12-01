module TranslatableSupport
  extend ActiveSupport::Concern

  included do
    extend Mobility
    include MonkeyPatchMobility
  end

  class_methods do
    def fallback_config
      config = {}
      available_locales_codes.each do |code|
        config[code.to_sym] = ActsAsTenant.current_tenant.default_locale.to_sym
      end
      config
    end

    def available_locales_codes
      ActsAsTenant.current_tenant&.available_langagues_codes || []
    end
  end
end
