class OrganizationCtaComponent < ViewComponent::Base
  attr_accessor(
    :product,
    :user
  )

  def initialize(
    product:,
    user: nil
  )
    self.user = user
    self.product = product
    super()
  end

  # def should_render?
  #   user&.organization_owner?
  # end

  def cta_link
    return organization_path(user.organization) if product.stripe_checkout_mode_free?

    return '#' if organization_buy_mode?
  end

  def data_attributes
    if product.stripe_checkout_mode_free?
      {}
    else
      { action: 'click->modal#open' }
    end
  end

  def organization_buy_mode?
    user.organization.management_mode_buy?
  end
end
