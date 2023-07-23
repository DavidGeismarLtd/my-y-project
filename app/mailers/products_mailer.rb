class ProductsMailer < ApplicationMailer
  def alert_product_published_in_test_mode
    @products = params[:products]
    @account = params[:account]
    mail(
      from: 'noreply@yunoo.io',
      to: @account.email_delivery,
      subject: I18n.t(
        'mailers.products.products_published_in_test_mode.subject'
      )
    )
  end
end
