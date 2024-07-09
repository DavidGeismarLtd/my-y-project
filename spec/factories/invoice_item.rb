# spec/factories/invoice_items.rb
#  id                      :bigint           not null, primary key
#  currency                :string
#  description             :string
#  quantity                :integer
#  total_without_tax_cents :integer
FactoryBot.define do
  factory :invoice_item do
    association :invoice, factory: :invoice
    association :product, factory: :product
    currency { 'eur' }
    description { 'MyString' }
    total_without_tax_cents { 1000 }
    quantity { 1 }
  end
end
