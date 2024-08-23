# spec/factories/yunoo_custom_field_definitions.rb
FactoryBot.define do
  factory :yunoo_custom_field_definition, class: 'Yunoo::CustomFieldDefinition' do
    association :account, factory: :account

    entity_type { 'user' } # or 'product'
    field_type { 'string' } # or any other valid field_type
    sequence(:name) { |n| "custom_field_#{n}" }

    # Optionally, add traits for different types of custom fields
    trait :text_field do
      field_type { 'text' }
    end

    trait :integer_field do
      field_type { 'integer' }
    end
  end
end
