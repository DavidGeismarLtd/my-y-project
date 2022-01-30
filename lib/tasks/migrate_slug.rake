# frozen_string_literal: true

# TODO: add logs
namespace :slugs do
  desc 'migrate slugs'
  task migrate: :environment do
    Account.find_each do |account|
      account.programs.each do |program|
        account.languages.each do |language|
          Mobility.with_locale language.code do
            program.update(yunoo_title: program.yunoo_title)
          end
        end
      end
    end
  end
end
