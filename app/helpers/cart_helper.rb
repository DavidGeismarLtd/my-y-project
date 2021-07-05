module CartHelper
  def count_cart_items_tag
    session[:cart] ||= []
    count_items = session[:cart].count
    if count_items > 0
      content_tag :div, id: 'cart-items-count', class: 'absolute bg-red rounded-full', style: 'background: red; top: -12px; right: -6px; width: 20px; text-align: center' do
        count_items.to_s
      end
    end
  end

  def cart_total
    total_price = 0
    session[:cart].map(&:symbolize_keys).map do |item|
      total_price += Product.find(item[:product_id]).price_cents
    end
    humanized_money_with_symbol(Money.new(total_price))
  end
end
