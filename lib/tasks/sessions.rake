# frozen_string_literal: true

# TODO: add logs
namespace :sessions do
  desc 'update full sessions'
  task update_full_sessions: :environment do
    Product.publication_status_published.find_each do |product|
      Sessions::UpdateSessionsAvailabilityService.call(product.id)
    end
  end
end
