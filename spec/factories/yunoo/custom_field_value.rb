# spec/factories/yunoo_custom_field_values.rb
FactoryBot.define do
  factory :yunoo_custom_field_value, class: 'Yunoo::CustomFieldValue' do
    account { association :account } # Pass down the account

    custom_field_definition { association :yunoo_custom_field_definition, account: }

    entity { association :user, account: } # Assume User factory accepts account

    value { 'Sample value' }

    trait :for_product do
      entity { association :product, account: }  # Assuming Product factory accepts account
      entity_type { 'Product' }
    end
  end
end
