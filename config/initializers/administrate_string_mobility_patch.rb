require "administrate/field/base"
require "rails"

module Administrate
  module Field
    module Mobility
      class String < Administrate::Field::Base
        class Engine < ::Rails::Engine
        end

        def self.permitted_attribute(attr, _options = nil)
          ActsAsTenant.current_tenant.available_languages_codes.map do |locale|
            "#{attr}_#{locale}".downcase.underscore
          end
        end
      end
    end
  end
end