module StripeEventsSupport
  def find_or_create_stripe_event(webhook_event)
    @stripe_event = StripeEvent.find_by(
      stripe_event_id: webhook_event['id']
    )
    raise EventAlreadyProcessedError, "event_id: #{webhook_event['id']}" if @stripe_event.present?

    @stripe_event = StripeEvent.create!(
      account: account,
      stripe_event_id: webhook_event.id,
      data: webhook_event
    )
  end

  def customer
    @customer ||= Customer.find(current_event.metadata[:user_id])
  end
end
