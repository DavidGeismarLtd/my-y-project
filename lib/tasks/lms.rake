# frozen_string_literal: true

# TODO: add logs
namespace :lms do
  desc 'Sync 360 to Zedental'
  task sync_360_zedental: :environment do
    Sync360ZedentalService.call
  end

  desc 'Create 360 sessions'
  task create_sessions: :environment do
    Program.publication_status_published.find_each do |program|
      Create360LearningSessionsService.call(
        program: program
      )
    end
  end
end
