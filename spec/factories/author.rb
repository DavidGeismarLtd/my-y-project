include ActionDispatch::TestProcess
FactoryBot.define do
  factory :author do
    association :account
    first_name { FFaker::Name.first_name }
    last_name { FFaker::Name.last_name   }
    headline { FFaker::Lorem.words(1).first }
    # avatar { Rack::Test::UploadedFile.new(Rails.root.join('spec', 'support', 'assets', 'test-image.png'), 'image/png') }
    bio { FFaker::Lorem.sentences(1).first }
    email { FFaker::Internet.email }
  end
end
