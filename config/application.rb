require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
# require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Yunoo
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.0
    config.middleware.use Rack::Deflater
    # config.eager_load_paths << Rails.root.join('lib')

    # Settings in config/environments/* take precedence over those specified here.
    # Application configuration can go into files in config/initializers
    # -- all .rb files in that directory are automatically loaded after loading
    # the framework and any gems in your application.

    # Don't generate system test files.
    config.datalayer_config = YAML.load_file(Rails.root.join('config', 'datalayer_config.yml')).with_indifferent_access
    config.view_component.preview_paths << "#{Rails.root}/spec/components/previews"
    config.generators.system_tests = nil

    config.i18n.default_locale = :fr

    config.generators do |g|
      g.helper     false
      g.assets     false
      g.rspec      false
    end
    config.action_dispatch.default_headers = {
      'X-Frame-Options' => 'ALLOWALL' # Allow specific domains
    }


    # https://guides.rubyonrails.org/engines.html#improving-engine-functionality
    overrides = "#{Rails.root}/app/overrides"
    Rails.autoloaders.main.ignore(overrides)

    config.to_prepare do
      Dir.glob("#{overrides}/**/*_override.rb").sort.each do |override|
        load override
      end
    end
  end
end
