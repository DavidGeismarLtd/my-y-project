# spec/factories/yunoo_paths.rb
FactoryBot.define do
  factory :yunoo_path, class: 'Yunoo::Path' do
    sequence(:identifier) { |n| "identifier_#{n}" }
    account

    after(:create) do |path|
      # Create or select courses that have the same account as the path
      courses = create_list(:yunoo_course, 3, account: path.account)

      # Create paths_steps with the same path and courses sharing the same account
      courses.each do |course|
        create(:yunoo_paths_step, path:, step: course)
      end
    end

    trait :with_image_cover do
      after(:build) do |path|
        path.image_cover.attach(io: File.open(Rails.root.join('spec', 'support', 'assets', 'test-image.png')),
                                filename: 'image.jpg', content_type: 'image/jpg')
      end
    end
  end
end
