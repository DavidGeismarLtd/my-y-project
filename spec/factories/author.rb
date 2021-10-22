FactoryBot.define do
  factory :author do
    association :account
    first_name { 'Paul' }
    last_name { 'Matout' }
    headline { 'Super dentiste' }
    avatar { fixture_file_upload(Rails.root.join('spec', 'support', 'assets', 'test-image.png'), 'image/png') }
    bio { 'Il a une dent contre les caries' }
    email { 'pedagogie@yunoo.com' }
  end
end
