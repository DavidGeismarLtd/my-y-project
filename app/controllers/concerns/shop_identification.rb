module ShopIdentification
  extend ActiveSupport::Concern

  def current_shop
    current_tenant&.shops&.first
  end
end
