class RefundCustomerMailer < ApplicationMailer
  def recap
    @payment_transaction = params[:refund].payment_transaction
    @customer = params[:refund].user
    @account = @customer.account
    @product = params[:refund].product
    @learning_item = params[:refund].learning_item

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: @account.account_mailer_from,
        to: @customer.email,
        subject: I18n.t('mailers.refund.subject', product_title: @product.yunoo_title,
                                                  account_name: @invoice.account.human_name)
      )
    end
  end
end
