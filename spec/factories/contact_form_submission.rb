FactoryBot.define do
  factory :contact_form_submission do
    first_name { 'Elon' }
    last_name { 'Musk' }
    email { 'elon@musk.com' }
    message { 'We need do talk' }

    trait :with_company do
      company_name { 'Tesla' }
    end
  end
end
