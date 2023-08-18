namespace :eu_bank_rates do
  desc 'Update bank rates (money gem))'
  desc "Update exchange rates from European Central Bank"
  task update: :environment do
    bank = EuCentralBank.new
    bank.update_rates # This fetches the rates from ECB

    # Optionally, you can save rates to a cache file to keep them between restarts
    cache_path = Rails.root.join('tmp', 'exchange_rates.xml')
    bank.save_rates(cache_path)

    puts "Exchange rates updated successfully."
  end
end
