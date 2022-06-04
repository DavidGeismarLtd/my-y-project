module CartSupport
  extend ActiveSupport::Concern
  # methods to update session in concern
  # cart syntaxic sugar Cart in controllers
  def empty_cart
    session["cart_#{current_tenant.id}"] = []
  end

  def session_cart_params
    {
      cart_items_attributes: session["cart_#{current_tenant.id}"]
    }
  end

  def cart
    @cart ||= Cart.new(session, current_tenant.id).build
  end
end
