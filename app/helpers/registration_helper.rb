module RegistrationHelper
  def product_title(registration)
    if registration.learning_item
      registration.learning_item.short_yunoo_title.strip
    else
      registration.product.yunoo_title
    end
  end
end
