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
            # NB
            # we want to dynamically generate methods in used locales only
            # (instead of all 165ish Mobility locales)
            # since we query the DB here, we need to restart the server each time we create a instance
            # of Language with a new :code
            #
            # an alternative would be to pass variables (locales) from the instance
            # down the :translates method but since Mobility plugins are ran at runtime,
            # not sure it is possible
            # for ex, if the attribute is defined on a Product instance, we want to pass
            # translates :headline, type: :string, validates_accessors: {
            #   locales: account.language&.distinct&.pluck(:code)&.map(&:to_sym)
            # }
          end

          # include Mobility::Validations::Concern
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

    # register_plugin(:validates_accessors, ValidatesAccessors)
  end
end
