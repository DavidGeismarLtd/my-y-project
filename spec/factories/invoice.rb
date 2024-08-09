FactoryBot.define do
  factory :invoice do
    association :user
    association :account
    total_without_tax_cents { 1000 }
    total_discount_cents { 0 }
    total_tax_cents { 100 }
    total_with_tax_cents { 1200 }
    currency { 'eur' }
    from_city { 'london' }
    from_company_name { 'My company' }
    from_company_number { 'My company number' }
    from_country { 'France' }
    from_email { 'mycompany@gmail.com' }
    from_line_1 { 'address' }
    from_postal_code { '92200' }
    from_tax_number { '123456789' }
    number { 'ECO-1' }
    status { 'paid' }
    to_city { 'Paris' }
    to_country { 'France' }
    to_email { 'customer@yunoo.io' }
    to_full_name { 'David GEISMAR' }
    to_first_name { 'David' }
    to_last_name { 'GEISMAR' }
    to_line_1 { 'address' }
    to_phone { '012389383838' }
    to_postal_code { 'W69LH' }
    to_tax_number { '67489932' }
    billable { user }

    trait :with_quote do
      after(:build) do |invoice|
        originator = create(
          :quote,
          account: invoice.account
        )
        product.originator = originator
      end
    end

    trait :with_subscription do
      after(:build) do |invoice|
        originator = create(
          :subscription,
          account: invoice.account
        )
        product.originator = originator
      end
    end

    trait :with_payment_transaction do
      after(:build) do |invoice|
        originator = create(
          :payment_transaction,
          account: invoice.account
        )
        product.originator = originator
      end
    end
  end
end
