require 'spec_helper'
require 'devise'

ENV['RAILS_ENV'] ||= 'test'


require File.expand_path('../config/environment', __dir__)
abort('The Rails environment is running in production mode!') if Rails.env.production?

require 'rspec/rails'

require Rails.root.join('spec', 'contexts', 'features', 'signed_in_organization_owner_context')
Dir[Rails.root.join('spec', 'support', '**', '*.rb')]
  .sort
  .each { |f| require f }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  puts e.to_s.strip
  exit 1
end

RSpec.configure do |config|
  config.include_context "signed_in_organization_owner_context", :signed_in_organization_owner_context
  config.include Devise::Test::ControllerHelpers, type: :component
  config.include ViewComponent::TestHelpers, type: :component
  config.include Capybara::RSpecMatchers, type: :component
  config.include PagesSupport
  config.include FactoryBot::Syntax::Methods
  config.include Warden::Test::Helpers
  config.include Devise::Test::IntegrationHelpers
  config.include ApplicationHelper
  config.include MoneyRails::ActionViewExtension
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!
  config.extend FeatureSubdomainHelpers, type: :feature
  config.include Devise::Test::ControllerHelpers, type: :controller
  config.include Devise::Test::ControllerHelpers, type: :view
  config.include(Shoulda::Matchers::ActiveModel, type: :model)
  config.include(Shoulda::Matchers::ActiveRecord, type: :model)
  config.include(ActionDispatch::TestProcess::FixtureFile)
  config.before(:each, type: :component) do
    @request = controller.request
  end
end

# FactoryBot.find_definitions
FactoryBot::SyntaxRunner.class_eval do
  include ActionDispatch::TestProcess
  include ActiveSupport::Testing::FileFixtures
end
