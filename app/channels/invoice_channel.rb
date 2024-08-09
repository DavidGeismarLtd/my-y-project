class InvoiceChannel < ApplicationCable::Channel
  def subscribed
    stream_from "invoice_#{params[:invoice_id]}"
  end
end
