class Invoice < ApplicationRecord
  before_create :create_sellsy_invoice
  belongs_to :user


  private

  def create_sellsy_invoice
    self.sellsy_invoice_id = send_request(
      'Document.create',
      sellsy_invoice_params
    )['response']
  end

  def sellsy_invoice_params
    {
      document: document_params
    }
  end

  def document_params
    {
      doctype: 'invoice',
      thirdid: user.sellsy_client_id
    }
  end
end
