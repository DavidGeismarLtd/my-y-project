# frozen_string_literal: true

# TODO: add logs
namespace :sessions do
  desc 'update full sessions'
  task update_sessions_availabibilities: :environment do
    Account.find_each do |account|
      account_locales = account.available_languages.present? ? account.available_languages.map(&:code) : account.default_locale
      account_locales.each do |locale|
        Mobility.with_locale(locale) do
          account.products.publication_status_published.find_each do |product|
            Sessions::UpdateSessionsAvailabilityService.call(product.id)
          end
        end
      end
    end
  end
end
