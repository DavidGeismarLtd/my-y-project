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
      groups = organization&.groups || []
      products.map(&:three_sixty_learning_groups).flatten + groups
    when 'rise_up'
      groups = organization&.groups || []
      products.map(&:rise_up_groups).flatten.uniq + groups
    else
      []
    end.compact.uniq
  end
end
