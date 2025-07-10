class HandlePostPaymentLinkService < ApplicationService
  attr_accessor :payment_link_id, :payment_link, :payment_transaction
  def initialize(payment_link_id:, payment_transaction:)
    self.payment_link_id = payment_link_id
    self.payment_link = PaymentLink.find(payment_link_id)
    self.payment_transaction = payment_transaction
  end

  def call
    payment_link = PaymentLink.find(@payment_link_id)
    payment_transaction.update(payment_link: payment_link)
    if payment_link.organization
      create_credits_for_organization!
    else
      register_customer_to_learning_items!
    end
    payment_link.update!(status: 'processed')
  end

  private

  def register_customer_to_learning_items!
    payment_link.learning_items.each do |learning_item|
      learning_item.register_user!(payment_transaction:)
    end
  end

  def create_credits_for_organization!
    payment_link.line_items.each do |item|
      Organizations::BulkCreditCreationService.call(
        organization_owner: payment_link.organization.organization_owner,
        product_id: item.product_id,
        quantity: item.quantity,  
        payment_transaction:,
      )
    end
  end
end