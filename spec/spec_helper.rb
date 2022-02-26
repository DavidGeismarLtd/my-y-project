$LOAD_PATH << '../lib'
require 'support/database_cleaner'
require 'webmock/rspec'
require 'vcr'

VCR.configure do |c|
  c.ignore_localhost = true
  c.ignore_hosts 'api.stripe.com'
  c.filter_sensitive_data('<STRIPE_SECRET_KEY>') { ENV['STRIPE_SECRET_KEY'] }
  c.cassette_library_dir = 'vcr_cassettes'
  c.allow_http_connections_when_no_cassette = false
  c.hook_into :webmock
  c.configure_rspec_metadata!
  c.ignore_request do |req|
    req.uri.include?('https://app.360learning.com/api/medias/program/')
  end
end

RSpec.configure do |config|
  config.filter_run_when_matching :focus
  config.example_status_persistence_file_path = 'failures.txt'

  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
end
