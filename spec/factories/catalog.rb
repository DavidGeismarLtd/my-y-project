# spec/factories/catalogs.rb

FactoryBot.define do
  factory :catalog do
    sequence(:name) { |n| "Catalog #{n}" }
    description { 'A description of the catalog.' }
    is_default { false }
    active_checkout_types_filter { true }
    active_fundings_filter { false }
    active_languages_filter { true }
    active_skills_filter { true }
    association :account

    trait :with_products do
      after(:create) do |catalog|
        create_list(:product, 3, account: catalog.account, catalogs: [catalog])
      end
    end

    trait :with_organization do
      after(:create) do |catalog|
        catalog.organization = create(:organization, account: catalog.account)
      end
    end

    trait :with_skills do
      after(:create) do |catalog|
        create_list(:skill, 3, account: catalog.account,
                               products: [create(:product, catalogs: [catalog], account: catalog.account)])
      end
    end

    trait :with_five_published_products do
      after(:create) do |catalog|
        create_list(:product, 5, :published, catalogs: [catalog], account: catalog.account)
      end
    end

    trait :with_five_draft_products do
      after(:create) do |catalog|
        create_list(:product, 5, :draft, catalogs: [catalog], account: catalog.account)
      end
    end
  end
end
