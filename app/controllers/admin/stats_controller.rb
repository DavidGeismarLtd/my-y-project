# app/controllers/admin/stats_controller.rb
module Admin
  class StatsController < Admin::ApplicationController
    def index
      @stats = {
        customer_count: Customer.count,
        payment_transaction_count: PaymentTransaction.live.count,
        organization_count: Organization.count,
        total_turnover: PaymentTransaction.live.sum(:total_with_tax_cents),
        ticket_todo_count: Ticket.where(status: 'todo').count,
        ticket_done_count: Ticket.where(status: 'done').count,
        registration_count: Registration.count
      }
    end
  end
end
