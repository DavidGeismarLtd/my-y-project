module Basket
  extend ActiveSupport::Concern

  included do
    def get_basket
      @basket = session[:basket].map(&:symbolize_keys)
    end

    def set_basket(items)
      empty_basket
      session[:basket] = items
    end

    def empty_basket
      session[:basket] = []
    end

    def add_to_basket(items)
      temp_basket = get_basket
      set_basket(temp_basket + items)
    end
  end
end
