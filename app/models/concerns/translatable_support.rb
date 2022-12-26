module TranslatableSupport
  extend ActiveSupport::Concern
  included do
    extend Mobility
    # def self.translates_enum(attr, type:)
    #   translates(attr.to_sym, type: )
    #   Language::SUPPORTED.each do |lang|
    #     self.send(attr.to_s.pluralize).each do |key, value|
    #       define_singleton_method("#{attr}_#{value}_#{lang}") do
    #         self.joins("#{type}_translations").where(
    #           "#{type}_translations": {
    #             value: value,
    #             locale: lang,
    #             key: attr
    #           }
    #         )
    #       end
    #     end
    #   end
    # end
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
