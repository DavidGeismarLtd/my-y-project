# frozen_string_literal: true

# TODO: add logs
namespace :tickets do
  desc 'Sync 360 to yunoo'
  task update_kind: :environment do
    Ticket.update_all(kind: 'generic_request')
  end
end
