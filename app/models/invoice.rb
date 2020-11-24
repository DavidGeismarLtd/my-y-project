class Invoice < ApplicationRecord
  before_create :create_sellsy_invoice
  belongs_to :user


  private

  def create_sellsy_prospect
    self.sellsy_invoice_id = send_request(
      'Document.create',
      sellsy_prospect_params
    )['response']
  end
end
