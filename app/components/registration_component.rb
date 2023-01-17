# frozen_string_literal: true

# A few registrations in the db don't have a product id
# maybe we should display some info related to the learning item rather than the product
# A card representing a registration
class RegistrationComponent < ViewComponent::Base
  attr_accessor :registration, :product

  def initialize(registration:)
    self.registration = registration
    self.product = registration.product.decorate
    super()
  end

  def path_to_lms_item
    helpers.pedagogical_space_path(
      lms_learning_item_global_id: registration.learning_item.to_global_id.to_s
    )
  end
end
