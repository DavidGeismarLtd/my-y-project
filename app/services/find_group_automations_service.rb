class FindGroupAutomationsService < ApplicationService
  attr_accessor :products, :account, :organization

  def initialize(products, account, organization = nil)
    self.products = products
    self.account = account
    self.organization = organization
    super()
  end

  def call
    case account.lms_type
    when 'three_sixty_learning'
      [products.map(&:three_sixty_learning_groups).flatten + organization&.groups].flatten.compact.uniq
    when 'rise_up'
      [products.map(&:rise_up_groups).flatten.uniq + organization&.groups].flatten.compact.uniq
    end
  end
end
