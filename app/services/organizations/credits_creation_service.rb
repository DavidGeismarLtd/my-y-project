require 'active_support/core_ext/hash/indifferent_access'

module Organizations
  class CreditsCreationService < ApplicationService
    attr_accessor(
      :organization_owner,
      :products_learning_items,
      :locale,
      :payment_transaction,
      :subscription,
      :invoice,
      :registration_request
    )

    # products_learning_items [{product_id:, learning_item_global_id, quantity:}]
    def initialize(
      organization_owner:,
      products_learning_items:,
      locale:,
      payment_transaction: nil,
      subscription: nil,
      invoice: nil,
      registration_request: nil
    )
      self.invoice = invoice
      self.organization_owner = organization_owner
      self.products_learning_items = products_learning_items
      self.locale = locale
      self.payment_transaction = payment_transaction
      self.subscription = subscription
      super()
    end

    def call
      products_learning_items.each do |product_learning_item|
        product_learning_item = product_learning_item.with_indifferent_access
        quantity = product_learning_item[:quantity].blank? ? 1 : product_learning_item[:quantity]
        Organizations::BulkCreditCreationService.call(
          organization_owner:,
          product_id: product_learning_item[:product_id],
          quantity:,
          payment_transaction:,
          subscription:,
          invoice:
        )
      end
    end
  end
end
