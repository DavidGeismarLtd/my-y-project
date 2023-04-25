# frozen_string_literal: true

# TODO: add logs
namespace :stats do
  desc 'stats'
  task kpis: :environment do
    {
      avg_transaction_price_cents: PaymentTransaction.avg_total_with_tax,
    }

  end
end
