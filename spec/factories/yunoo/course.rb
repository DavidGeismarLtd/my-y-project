FactoryBot.define do
  factory :yunoo_course, class: 'Yunoo::Course' do
    association :account
    name { FFaker::Lorem.sentences(1).first }
    description { FFaker::Lorem.paragraph }
    duration_in_minutes { rand(30..180) }
    video_url { FFaker::Internet.http_url }
    identifier { SecureRandom.uuid }

    after(:build) do |course|
      # Ensuring unique identifier within the account scope
      while Yunoo::Course.exists?(identifier: course.identifier, account_id: course.account_id)
        course.identifier = SecureRandom.uuid
      end
    end
  end
end
