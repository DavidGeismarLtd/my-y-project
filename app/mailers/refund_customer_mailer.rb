class RefundCustomerMailer < ApplicationMailer
  include MailerHelper
  def recap
    @payment_transaction = params[:refund].payment_transaction
    @customer = params[:refund].user
    @product = params[:refund].product
    @learning_item = params[:refund].learning_item
    mail(
      from: account_mailer_from(@user.account),
      to: @customer.email,
      subject: I18n.t('mailers.refund.subject', product_title: @product.yunoo_title,
                                                account_name: @invoice.account.human_name)
    )
  end
end
