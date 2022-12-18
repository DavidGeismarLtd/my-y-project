# frozen_string_literal: true

# A card representing a product
class ProductComponent < ViewComponent::Base
  attr_accessor(
    :product,
    :user,
    :organization,
    :show_price,
    :link_target,
    :currency
  )

  def initialize(
    product:,
    currency: nil,
    user: nil,
    organization: nil,
    show_price: true,
    link_target: nil
  )
    self.product = product.decorate
    self.user = user
    self.organization = organization
    self.show_price = show_price
    self.link_target = link_target
    self.currency = currency
    super()
  end
end
