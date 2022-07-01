module Mobility
  # Mobility plugins.
  module Plugins
    # Adds accessor validation so you can easily validate accessor attributes like +name_en+.
    module ValidatesAccessors
      extend Plugin

      default true

      initialize_hook do |*names|
        if options[:validates_accessors] &&
           !options[:fallthrough_accessors] &&
           !options[:locale_accessors]

          warn 'The Validates Accessors plugin depends on Fallthrough Accessors or Locale '\
               'Accessors being enabled, but both options are falsey'
        else
          names.each do |name|
            define_accessors_locales(name, Language.distinct.pluck(:code).map(&:to_sym))
          end

          include Mobility::Validations::Concern
        end
      end

      private

      def define_accessors_locales(name, locales)
        module_eval <<~RUBY, __FILE__, __LINE__ + 1
          def mobility_accessors_locales_#{name}
            #{locales}
          end
        RUBY
      end
    end

    register_plugin(:validates_accessors, ValidatesAccessors)
  end
end
