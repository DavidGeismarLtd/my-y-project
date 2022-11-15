module ProductGtmSupport
  extend ActiveSupport::Concern
  def build_for_gtm
    {
      item_id: id,
      item_name: yunoo_title,
      currency: account.shop.currency,
      price: price_cents,
      item_category: categories_for_gtm,
      quantity: 1
    }
  end

  def build_free_product_for_gtm
    [
      {
        item_id: id,
        item_name: yunoo_title,
        currency: account.shop.currency,
        item_category: categories_for_gtm,
        free: true,
        price: 0,
        quantity: 1
      }
    ]
  end
end
