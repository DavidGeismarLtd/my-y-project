# frozen_string_literal: true

namespace :after_production_db_pull do
  desc 'Reset db for development'
  task update_accounts_subdomain: :environment do
    Account.find_each do |account|
      gc = account.global_config
      gc.maintenance_mode = false
      gc.save!
      account.subdomain = account.name.gsub(' ', '').underscore
      account.domain = 'lvh.me'
      account.save!
    end
  end
end
