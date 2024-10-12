module Paystack
  class FetchPaymentPageService < ApplicationService
    attr_accessor :page_url, :payment_mode, :account

    def initialize(account:, page_url:, payment_mode:)
      self.account = account
      self.page_url = page_url
      self.payment_mode = payment_mode
    end

    def call
      paystack_client(payment_mode).retrieve_page(page_id)
    end

    def page_id
      page_url.split('/').last
    end

    def paystack_client(payment_mode)
      @paystack_client ||= ::Paystack::ClientService.call(account, payment_mode)
    end
  end
end
