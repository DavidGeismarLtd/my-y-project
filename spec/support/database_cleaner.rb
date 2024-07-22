# Strategy	Speed	Thoroughness	Use Cases
# Transaction	Fast	High	Most unit tests and simple feature tests where multiple connections/processes are not involved.
# Truncation	Slow	Very High	Integration tests, feature tests involving JavaScript, or complex tests needing complete isolation.
# Deletion	Medium	Medium	Tests where truncation is too slow, but transactions can't be used, and primary key sequences are not a concern.
RSpec.configure do |config|
  # This block runs before the entire test suite is executed
  config.before(:suite) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.clean_with(:truncation)
  end

  config.before(:each, :clean_db) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.clean_with(:truncation)
    DatabaseCleaner.start
  end

  config.after(:each, :clean_db) do
    DatabaseCleaner.clean
  end
end
