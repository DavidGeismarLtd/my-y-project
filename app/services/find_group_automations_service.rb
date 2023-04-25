class FindGroupAutomationsService < ApplicationService
  attr_accessor :products, :account

  def initialize(products, account)
    self.products = products
    self.account = account
    super()
  end

  def call
    case account.lms_type
    when 'three_sixty_learning'
      products.map(&:three_sixty_learning_groups).flatten.uniq
    when 'rise_up'
      products.map(&:rise_up_groups).flatten.uniq
    end
  end
end
