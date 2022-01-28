FactoryBot.define do
  factory :payment_links_product do
    association :account
    association :payment_link
    association :product
  end
end
