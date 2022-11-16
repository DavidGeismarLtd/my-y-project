class FindGroupAutomationsService < ApplicationService
  attr_accessor :products

  def initialize(products)
    self.products = products
    super()
  end

  def call
    groups = []
    products.each do |product|
      groups.push(product.groups)
    end
    groups.flatten.uniq
  end
end
