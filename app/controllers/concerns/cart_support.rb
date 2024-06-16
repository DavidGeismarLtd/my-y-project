module CartSupport
  extend ActiveSupport::Concern
  # methods to update session in concern
  # cart syntaxic sugar Cart in controllers
  def empty_cart
    session["cart_#{current_tenant.id}"] = []
  end

  def session_cart_items_attributes
    session["cart_#{current_tenant.id}"]&.map do |item|
      item.merge('currency' => session["tenant_#{current_tenant.id}_currency"])
    end || []
  end

  def session_cart_params
    {
      cart_items_attributes: session_cart_items_attributes,
      currency: session["tenant_#{current_tenant.id}_currency"]
    }
  end

  def cart
    @cart ||= Cart.new(session_cart_params)
  end

  def cart_total
    @cart_total ||= loaded_cart_items.reduce(0) do |total, item|
      total + item[:product].default_price_without_tax_cents
    end
  end

  def cart_items_for_gtm
    @cart_items_for_gtm ||= loaded_cart_items.map do |item|
      {
        item_id: item[:product].id,
        item_name: item[:product].yunoo_title,
        currency: session["tenant_#{current_tenant.id}_currency"],
        price: item[:product].default_price_without_tax_cents,
        quantity: 1
      }
    end
  end

  def cart_includes_product(product_id)
    cart.cart_items.map(&:product_id).include?(product_id)
  end

  def loaded_cart_items
    @loaded_cart_items ||= cart.cart_items.map do |item|
      {
        product: Product.find(item.product_id),
        learning_item_global_id: GlobalID::Locator.locate(item.learning_item_global_id)
      }
    end
  end
end
