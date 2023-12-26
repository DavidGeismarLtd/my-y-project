# spec/factories/yunoo_paths.rb
FactoryBot.define do
  factory :yunoo_path, class: 'Yunoo::Path' do
    sequence(:identifier) { |n| "identifier_#{n}" }
    account

    after(:build) do |path|
      # Assuming you have a factory for paths_steps and courses
      path.paths_steps << build_list(:yunoo_paths_step, 3, yunoo_path: path)
    end

    trait :with_image_cover do
      after(:build) do |path|
        path.image_cover.attach(io: File.open(Rails.root.join('spec', 'support', 'fixtures', 'image.jpg')),
                                filename: 'image.jpg', content_type: 'image/jpg')
      end
    end
  end
end
