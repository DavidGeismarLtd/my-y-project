class PaymentTransactionChannel < ApplicationCable::Channel
  def subscribed
    stream_from "payment_transaction_#{params[:payment_transaction_id]}"
  end
end