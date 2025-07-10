module CartHelper
  def count_cart_items_tag
    session["cart_#{current_tenant.id}"] ||= []
    count_items = session["cart_#{current_tenant.id}"].count
    return unless count_items > 0

    content_tag :div, id: 'cart-items-count', class: 'absolute bg-primary btn-text-primary rounded-full outline outline-solid outline-white',
                      style: 'top: -4px; right: -4px; width: 20px; text-align: center' do
      count_items.to_s
    end
  end

  def cart_total
    total_price = 0
    session["cart_#{current_tenant.id}"].map(&:symbolize_keys).map do |item|
      total_price += Product.find(item[:product_id]).price_without_tax_cents.to_i * item[:quantity].to_i
    end
    humanized_money_with_symbol(Money.new(total_price))
  end
end
