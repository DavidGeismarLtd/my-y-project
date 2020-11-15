RSpec.configure do |config|
  config.before(:each) do
      FactoryBot.reload
  end
  config.before(:suite) do
    DatabaseCleaner.strategy = :truncation
    DatabaseCleaner.clean_with(:truncation)
  end

  config.around(:all) do |example|
    DatabaseCleaner.cleaning do
      example.run
    end
  end
end
