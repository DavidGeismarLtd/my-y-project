# frozen_string_literal: true

# TODO: add logs
namespace :lms do
  desc 'Sync 360 to ecommerce-premium'
  task sync_360_ecommerce_premium: :environment do
    Sync360Service.call
  end

  desc 'Create 360 sessions'
  task create_sessions: :environment do
    # heroku scheduler cannot trigger this task once a week
    # so we trigger it everyday with a condition
    if Date.today.saturday?
      Program.publication_status_published.find_each do |program|
        Create360LearningSessionsService.call(
          program: program
        )
      end
    end
  end
end
