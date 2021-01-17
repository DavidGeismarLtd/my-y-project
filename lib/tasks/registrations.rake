namespace :registrations do
  desc "Close ended registrations"
  task close: :environment do
    CloseEndedRegistrationsService.call
  end
end
