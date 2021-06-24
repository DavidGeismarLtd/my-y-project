module CartHelper
  def count_cart_items_tag
    session[:cart] ||= []
    count_items = session[:cart].count
    if count_items > 0
      content_tag :div, id: 'cart-items-count', class: 'absolute bg-red rounded-full', style: 'background: red; top: 0px; right: 0px; width: 20px; text-align: center' do
        count_items.to_s
      end
    end
  end

  def cart_total
    total_price = 0
    session[:cart].map do |item|
      total_price += Product.find(item[:product_id]).price_cents
    end
    total_price
  end
end
