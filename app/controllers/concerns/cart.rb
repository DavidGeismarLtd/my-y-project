module Cart
  extend ActiveSupport::Concern

  included do
    def get_cart
      @cart = session[:cart].map(&:symbolize_keys)
    end

    def set_cart(items)
      empty_cart
      session[:cart] = items
    end

    def empty_cart
      session[:cart] = []
    end

    def add_to_cart(items)
      temp_cart = get_cart
      set_cart(temp_cart + items)
    end
  end
end
