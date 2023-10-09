class DemoAccountCreationJob < ApplicationJob
  queue_as :default
  sidekiq_options retry: false

  def perform(answers)
    DemoAccountCreationService.new(**answers).call
  end
end
