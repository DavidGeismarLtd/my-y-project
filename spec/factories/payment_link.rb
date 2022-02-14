FactoryBot.define do
  factory :payment_link do
    association :account
    name { 'first payment link' }
    description { 'a first payment link' }
    trait :with_a_single_product do
      after(:create) do |payment_link|
        product = create(
          :product,
          account: payment_link.account
        )
        create(
          :payment_links_product,
          account: payment_link.account,
          payment_link: payment_link,
          product: product
        )
      end
    end

    trait :with_two_products do
      after(:create) do |payment_link|
        product = create(
          :product,
          account: payment_link.account
        )
        create(
          :payment_links_product,
          account: payment_link.account,
          payment_link: payment_link,
          product: product
        )
      end
    end

    trait :with_success_url do
      success_url { 'http://my-success-url' }
    end

    trait :with_cancel_url do
      cancel_url { 'http://my-cancel-url' }
    end
  end
end
