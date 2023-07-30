namespace :eu_bank_rates do
  desc 'Update bank rates (money gem))'
  task update_rates: :environment do
    EuCentralBank.new.update_rates
  end
end
