module Mobility
  module Plugins
    module FallbackProc
      module FallbackProcPlugin
        extend ::Mobility::Plugin

        requires :backend, include: :before

        included_hook do |_, backend_class|
          backend_class.include BackendReader.new(options[:fallback_proc])
        end

        class BackendReader < Module
          def initialize(fallback_proc)
            define_method :read do |locale, **options|
              value = super(locale, **options)

              return value if !fallback_proc || value.present?

              fallback_locale = model.instance_exec(&fallback_proc)

              return value if fallback_locale.blank?

              super(fallback_locale, **options)
            end
          end
        end

        ::Mobility::Plugins.register_plugin(:fallback_proc, FallbackProcPlugin)
      end
    end
  end
end
