module Paystack
  class UpsertPlanService < ApplicationService
    PAYSTACK_INTERVAL_MAPPING = {
      'day' => 'daily',
      'week' => 'weekly',
      'month' => 'monthly',
      'year' => 'yearly'
    }
    MODES = %w[test].freeze
    attr_accessor :product, :account

    def initialize(product:)
      self.product = product
      self.account = product.account
      puts("product_id: #{product.id}")
      puts("account: #{account}")
      super()
    end

    def call
      # how do we handle multicurrncy
      MODES.each(
        &method(:create_or_update_plan)
      )
    end

    protected

    def create_or_update_plan(mode)
      if product.send("paystack_#{mode}_plan_id")
        update_paystack_plan(mode)
      else
        create_paystack_plan(mode)
      end
    end

    def create_paystack_plan(mode)
      paystack_plan = paystack_client(mode).create_plan(paystack_plan_params)
      product.update_column("paystack_#{mode}_plan_id", paystack_plan.id)
    end

    def update_paystack_plan(mode)
      paystack_client(mode).update_plan(
        product.send("paystack_#{mode}_plan_id"),
        paystack_plan_params
      )
    end

    def paystack_plan_params
      {
        name: product.paystack_product_name,
        description: product.paystack_product_description,
        # is it price with or without tax?
        amount: product.default_price_without_tax_cents,
        # to change when multicurrency
        currency: account.default_currency_code,
        interval: PAYSTACK_INTERVAL_MAPPING[product.price_recurring_interval],
        send_invoices: false
      }
    end

    def paystack_client(mode)
      @paystack_client ||= ::Paystack::ClientService.call(account, mode)
    end
  end
end
