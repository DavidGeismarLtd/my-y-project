namespace :registration do
  desc "This task closes ended registrations"
  task close: :environment do
    CloseEndedRegistrationsService.call
  end
end
