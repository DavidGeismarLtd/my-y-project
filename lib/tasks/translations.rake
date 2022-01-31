# frozen_string_literal: true

# TODO: add logs
namespace :translations do
  desc 'migrate slugs'
  task migrate_slugs: :environment do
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

  desc 'migrate arguments'
  task migrate_arguments: :environment do
    Account.find_each do |account|
      account.arguments.each do |argument|
        Mobility.with_locale account.default_locale do
          argument.description = argument.description
          argument.save(validate: false)
        end
      end
    end
  end

end
