module Paystack
  class FetchPageMetadataService < ApplicationService
    attr_accessor :page_url, :payment_mode, :account

    def initialize(account:, page_url:, payment_mode:)
      self.account = account
      self.page_url = page_url
      self.payment_mode = payment_mode
    end

    def call
      @paystack_payment_page ||= paystack_client(payment_mode).retrieve_page(page_id)
      @paystack_payment_page.metadata.with_indifferent_access
    end

    def page_id
      page_url.split('/').last
    end

    def paystack_client(payment_mode)
      @paystack_client ||= ::Paystack::ClientService.call(account, payment_mode)
    end
  end
end
