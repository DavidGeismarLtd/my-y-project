class Product < ApplicationRecord
  include Sellsy
  before_create :create_sellsy_catalog_item

  belongs_to :item, polymorphic: true
  validates :price_in_cents, presence: true

  scope :for_sale, -> { where(deprecated: false) }

  def price_in_euros
    return price_in_cents / 100 if price_in_cents

    0
  end

  private

  def create_sellsy_catalog_item
    self.sellsy_catalog_item_id = send_request(
      'Catalogue.create',
      sellsy_catalog_item_params
    )['response']['service_id']
  end

  def sellsy_catalog_item_params
    {
      type: 'service',
      service: {
        name: item.title,
        tradename: item.title,
        unitAmount: price_in_euros,
        unitAmountIsTaxesFree: 'Y',
        actif: 'Y',
        unit: 'forfaitaire',
        taxrate: '0,00'
      }
    }
  end
end
