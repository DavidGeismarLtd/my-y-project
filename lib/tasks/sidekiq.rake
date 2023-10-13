namespace :sidekiq do
  desc 'Clears all Sidekiq queues'
  task clear_queues: :environment do
    require 'sidekiq/api'
    Sidekiq::Queue.all.each(&:clear)
    puts 'Cleared all Sidekiq queues'
  end

  desc 'Clears all Sidekiq queues, retries, scheduled jobs, and statistics'
  task clear_all: :environment do
    require 'sidekiq/api'

    # Clear all queues
    Sidekiq::Queue.all.each(&:clear)

    # Clear all retries
    Sidekiq::RetrySet.new.clear

    # Clear all scheduled jobs
    Sidekiq::ScheduledSet.new.clear

    # Clear all job statistics
    Sidekiq::Stats.new.reset

    puts 'Cleared everything related to Sidekiq'
  end
end