module ShopIdentification
  extend ActiveSupport::Concern

  def current_shop
    current_tenant&.shop
  end
end
