class OrganizationCreditsChannel < ApplicationCable::Channel
  def subscribed
    stream_from "organization_credits:#{params[:organization_id]}"
  end

  def unsubscribed
    stop_all_streams
    # Any cleanup needed when channel is unsubscribed
  end
end
