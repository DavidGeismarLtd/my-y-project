# Strategy	Speed	Thoroughness	Use Cases
# Transaction	Fast	High	Most unit tests and simple feature tests where multiple connections/processes are not involved.
# Truncation	Slow	Very High	Integration tests, feature tests involving JavaScript, or complex tests needing complete isolation.
# Deletion	Medium	Medium	Tests where truncation is too slow, but transactions can't be used, and primary key sequences are not a concern.
RSpec.configure do |config|
  config.before(:suite) do
    DatabaseCleaner.clean_with(:truncation)
    DatabaseCleaner.strategy = :transaction
  end

  config.around(:each) do |example|
    DatabaseCleaner.cleaning do
      example.run
    end
  end

  config.before(:each, use_truncation: true) do
    DatabaseCleaner.strategy = :truncation
  end

  config.after(:each, use_truncation: true) do
    DatabaseCleaner.strategy = :transaction
  end
end
