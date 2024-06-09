$LOAD_PATH << '../lib'
require 'support/database_cleaner'
require 'simplecov'
SimpleCov.start do
  add_filter '/spec/'
  add_filter '/config/'
  add_filter '/db/'
  add_filter '/log/'
  add_filter '/public/'
  add_filter '/vender/'
  add_filter '/bin/'
  add_filter 'app/dashboards/'
  add_filter 'app/controllers/admin/'
  add_filter 'app/services/seed'
  add_filter 'app/services/demo_account_creation_service'
  add_filter 'app/services/demo_accounts_controller'
end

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

# Silence +STDOUT+ temporarily.
#
# &block:: Block of code to call while +STDOUT+ is disabled.
#
def spec_helper_silence_stdout(&)
  spec_helper_silence_stream($stdout, &)
end

def spec_helper_silence_stderr(&)
  spec_helper_silence_stream($stderr, &)
end

# Back-end to #spec_helper_silence_stdout; silences arbitrary streams.
#
# +stream+:: The output stream to silence, e.g. <tt>$stdout</tt>
# &block::   Block of code to call while output stream is disabled.
#
def spec_helper_silence_stream(stream)
  old_stream = stream.dup
  stream.reopen(File::NULL)
  stream.sync = true

  yield
ensure
  stream.reopen(old_stream)
  old_stream.close
end

def spec_helper_silence
  old_stdout_stream = $stdout.dup
  $stdout.reopen(File::NULL)
  $stdout.sync = true
  old_sterr_stream = $stderr.dup
  $stderr.reopen(File::NULL)
  $stderr.sync = true

  yield
ensure
  $stdout.reopen(old_stdout_stream)
  old_stdout_stream.close
  $stderr.reopen(old_sterr_stream)
  old_sterr_stream.close
end
