require 'spec_helper'
require 'devise'

ENV['RAILS_ENV'] ||= 'test'

require File.expand_path('../config/environment', __dir__)
abort('The Rails environment is running in production mode!') if Rails.env.production?
require 'rspec/rails'

require Rails.root.join('spec', 'contexts', 'features', 'base_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_organization_owner_context')
require Rails.root.join('spec', 'contexts', 'features', 'signed_in_customer_context')
require Rails.root.join('spec', 'contexts', 'features', 'rise_up', 'direct_buy')
require Rails.root.join('spec', 'contexts', 'features', 'moodle', 'direct_buy')
require Rails.root.join('spec', 'contexts', 'features', 'three_sixty_learning', 'direct_buy')
require Rails.root.join('spec', 'contexts', 'features', 'learning_management_systems', 'rise_up')
require Rails.root.join('spec', 'contexts', 'features', 'learning_management_systems', 'three_sixty_learning')
require Rails.root.join('spec', 'contexts', 'features', 'learning_management_systems', 'moodle')
require Rails.root.join('spec', 'contexts', 'rise_up_account_context')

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

  config.before(:suite) do
    system("RAILS_ENV=test bin/webpacker compile")
  end
  # the order of inclusion is important here ! especially with before blocks..
  config.include_context 'learning_management_systems/rise_up', :rise_up
  config.include_context 'learning_management_systems/moodle', :moodle
  config.include_context 'learning_management_systems/three_sixty_learning', :three_sixty_learning
  config.include_context 'rise_up/direct_buy', :rise_up_direct_buy_context
  config.include_context 'three_sixty_learning/direct_buy', :three_sixty_learning_direct_buy_context
  config.include_context 'moodle/direct_buy', :moodle_direct_buy_context
  config.include_context 'features_base_context', :features_base_context
  config.include_context 'signed_in_customer_context', :signed_in_customer_context
  config.include_context 'signed_in_organization_owner_context', :signed_in_organization_owner_context
  config.include_context 'rise_up_account_context', :rise_up_account_context

  config.include Test::SessionSupport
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
