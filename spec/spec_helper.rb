$LOAD_PATH << '../lib'
require 'support/database_cleaner'
require 'simplecov'
SimpleCov.start

# Disable all http connections
RSpec.configure do |config|
  config.filter_run_when_matching :focus
  config.example_status_persistence_file_path = 'failures.txt'
  config.before(:each, type: :request) do
    host! 'subdomain.lvh.me'
  end

  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
end
