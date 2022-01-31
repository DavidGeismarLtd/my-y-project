# frozen_string_literal: true

# TODO: add logs
namespace :translations do
  desc 'migrate slugs'
  task migrate_slugs: :environment do
    Account.find_each do |account|
      account.programs.each do |program|
        account.languages.each do |language|
          Mobility.with_locale language.code do
            program.save(validate: false)
          end
        end
      end
    end
  end
end
