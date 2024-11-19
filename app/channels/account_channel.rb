class AccountChannel < ApplicationCable::Channel
  def subscribed
    stream_from "account_#{params[:account_id]}"
  end
end
