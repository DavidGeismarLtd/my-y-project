# frozen_string_literal: true

# TODO: add logs
namespace :lms do
  desc 'Sync 360 to Zedental'
  task sync_360_zedental: :environment do
    Sync360ZedentalService.call
  end
end
