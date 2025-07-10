class QuoteChannel < ApplicationCable::Channel
  def subscribed
    stream_from "quote_#{params[:quote_id]}"
  end
end
