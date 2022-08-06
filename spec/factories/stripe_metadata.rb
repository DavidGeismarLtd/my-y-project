FactoryBot.define do
  factory :stripe_metadata, class: OpenStruct do
    shop_id { '11' }
    user_id { '1602' }
    products { '[{"product_id":"418","learning_item_global_id":"gid://yunoo/Session/10586"}]' }
    account_id { '56' }
    user_locale { 'en' }
  end
end
