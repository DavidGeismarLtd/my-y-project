class OrderFulfillmentMailer < ApplicationMailer
  RECEIVER_EMAIL = 'contact@starter_plan.com'
  default from: RECEIVER_EMAIL

  def confirm(order)
    @program = Product.find(order[:product_id]).item
    @order = order
    logger.info 'sending order confirmation email...'
    mail(
      to: order[:email],
      subject: 'Votre commande a bien été traitée, voici votre confirmation'
    )
  end
end
