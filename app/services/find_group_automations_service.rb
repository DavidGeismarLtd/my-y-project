class FindGroupAutomationsService < ApplicationService
  attr_accessor :products

  def initialize(products)
    self.products = products
    super()
  end

  def call
    products.map(&:groups).flatten.uniq
  end
end
