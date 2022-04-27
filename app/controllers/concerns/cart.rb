module Cart
  extend ActiveSupport::Concern

  def cart
    session["cart_#{current_tenant.id}"] ||= []
    session["cart_#{current_tenant.id}"].map(&:symbolize_keys)
  end

  def empty_cart
    session["cart_#{current_tenant.id}"] = []
  end

  def cart_total
    @cart_total ||= loaded_cart_items.reduce(0) do |total, item|
      total + item[:product].price_cents
    end
  end

  def cart_items_for_gtm
    @cart_items_for_gtm ||= loaded_cart_items.map do |item|
      {
        item_id: item[:product].id,
        item_name: item[:product].yunoo_title,
        currency: current_tenant.shop.currency,
        price: item[:product].price_cents,
        quantity: 1
      }
    end
  end

  def cart_includes_product(product_id)
    cart.pluck(:product_id).include?(product_id)
  end

  def loaded_cart_items
    @loaded_cart_items ||= cart.map do |item|
      {
        product: Product.find(item[:product_id]),
        learning_item_global_id: GlobalID::Locator.locate(item[:learning_item_global_id])
      }
    end
  end
end
