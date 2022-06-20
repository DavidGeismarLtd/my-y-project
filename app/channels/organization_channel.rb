class OrganizationChannel < ApplicationCable::Channel
  def subscribed
    organization = Organization.find(params[:organization_id])
    stream_from organization
  end

  def unsubscribed
    stop_all_streams
    # Any cleanup needed when channel is unsubscribed
  end
end
