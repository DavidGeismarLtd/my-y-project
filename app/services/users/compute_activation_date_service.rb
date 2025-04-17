module Users
  class ComputeActivationDateService < ApplicationService
    attr_accessor :products

    def initialize(products: [])
      self.products = products
      super()
    end

    def call
      if products.empty?
        return nil
      end
      # Get the earliest activation date from the products
      activation_dates = products.map do |product|
        product.learning_item&.activation_date
      end
      activation_dates.compact!
      return nil if activation_dates.empty?
      activation_dates.min
    end
  end
end