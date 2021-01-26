class Invoice < ApplicationRecord

  SELLSY_DOC_TYPE = 'invoice'
  include Sellsy

  belongs_to :user

  class << self
    def create_with_sellsy!(user:, amount:, row_params:)
      invoice = create(user: user)
      invoice.tap { |i|
        Rails.logger.info 'Creating Sellsy Invoice'
        i.create_sellsy_invoice(row_params)
        Rails.logger.info 'Marking Sellsy Invoice as due'
        i.update_step('due')
        Rails.logger.info 'Paying Sellsy Invoice'
        i.pay!(amount, invoice.retrieve_sellsy_invoice['thirdid'])
        i.get_public_link
      }
    end
  end

  def create_sellsy_invoice(row_params)
    resp = send_request(
      'Document.create',
      sellsy_invoice_params(row_params)
    )['response']
    update(sellsy_doc_id: resp['doc_id'])
  end

  def retrieve_sellsy_invoice
    send_request(
      'Document.getOne',
      {
        doctype: SELLSY_DOC_TYPE,
        docid:  sellsy_doc_id
      }
    )['response']
  end

  def get_public_link
    resp = send_request(
      'Document.getPublicLink_v2',
      {
        doctype: SELLSY_DOC_TYPE,
        docid:  sellsy_doc_id
      }
    )['response']['pdf']
    binding.pry
    update(sellsy_pdf_link: "https://sellsy.com/#{resp}")
  end

  def sellsy_invoice_params(row_params)
    {
      document: document_params,
      row: row_params
    }
  end

  def pay!(amount, thirdid)
    send_request(
      'Document.createPayment',
      payment: sellsy_payment_params(amount, thirdid)
    )
  end

  def update_step(status)
    send_request(
      'Document.updateStep',
      {
        docid: sellsy_doc_id,
        document: {
          doctype: SELLSY_DOC_TYPE,
          step: status
        }
      }
    )
  end

  private

  def document_params
    {
      doctype: SELLSY_DOC_TYPE,
      thirdid: user.sellsy_client_id,
      payMediums: [ENV.fetch('SELLSY_PAYMENT_MEDIUM_CREDIT_CARD_ID')]
    }
  end

  def sellsy_payment_params(amount, thirdid)
    {
      date: Time.current.to_i,
      amount: amount,
      medium: ENV.fetch('SELLSY_PAYMENT_MEDIUM_CREDIT_CARD_ID'),
      email: 'Y',
      doctype: SELLSY_DOC_TYPE,
      docid: sellsy_doc_id
    }
  end

  def row_params
    {
      "row_type"           => "item",
      "row_linkedid"       => "8637492",
      "row_name"           => "API - test",
      "row_notes"          => "Lorem ipsum note",
      "row_taxid"          => ENV.fetch('DEFAULT_SELLSY_TAX_ID'),
      "row_unit"           => "forfaitaire",
      "row_unitAmount"     => 31.9123,
      "row_qt"             => 1,
      "row_purchaseAmount" => 31.9123
    }
  end
end
