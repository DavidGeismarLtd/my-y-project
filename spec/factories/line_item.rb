# == Schema Information
#
# Table name: line_items
#
#  id                 :bigint           not null, primary key
#  line_itemable_type :string
#  quantity           :integer
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  line_itemable_id   :bigint
#  product_id         :bigint           not null
#
# Indexes
#
#  index_line_items_on_account_id     (account_id)
#  index_line_items_on_line_itemable  (line_itemable_type,line_itemable_id)
#  index_line_items_on_product_id     (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#
# spec/factories/line_items.rb
FactoryBot.define do
  factory :line_item do
    # polymorphic line_itemable association
    association :product
    association :account
    quantity { 1 }

    trait :with_invoice do
      association :line_itemable, factory: :invoice
    end

    trait :with_quote do
      association :line_itemable, factory: :quote
    end

    after(:build) do |line_item|
      line_item.line_itemable ||= build(:quote, account: line_item.account)
    end

    trait :with_registration_request do
      after(:build) do |line_item|
        line_item.line_itemable = build(:registration_request, account: line_item.account)
      end
    end
  end
end
