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
      unless User.find_by(email: 'davidgeismar@yunoo.io', account_id: account.id)
        manager = Manager.new(
          email: 'davidgeismar@yunoo.io',
          password: 'password',
          password_confirmation: 'password',
          account_id: account.id
        )
        manager.skip_confirmation!
        manager.save(validate: false)
      end
      account.save!
    end
  end
end
