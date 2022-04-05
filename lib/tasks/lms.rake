# frozen_string_literal: true

# TODO: add logs
namespace :lms do
  desc 'Sync 360 to yunoo'
  task sync_360_ecommerce_premium: :environment do
    Sync360Service.call
  end
end
