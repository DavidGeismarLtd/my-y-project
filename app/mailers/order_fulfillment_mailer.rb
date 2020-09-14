class OrderFulfillmentMailer < ApplicationMailer
  RECEIVER_EMAIL = 'contact@zedental.com'
  default from: RECEIVER_EMAIL

  def confirm order
    @training = Training.find(order[:product_id])
    @order = order
    logger.info "sending order confirmation email..."
    mail(
      to: order[:email],
      subject: 'Votre commande a bien été traitée, voici votre facture'
    )
  end
end
