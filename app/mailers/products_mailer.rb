class ProductsMailer < ApplicationMailer
  def alert_products_published_in_test_mode
    @products = params[:products]
    @account = params[:account]

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @account.email_delivery,
        subject: I18n.t(
          'mailers.products.alert_products_published_in_test_mode.subject', locale: @account.default_language_code
        )
      )
    end
  end

  def alert_products_with_archived_related_lms_objects
    @product = params[:product]
    @account = params[:account]
    @archived_learning_item = params[:archived_learning_item]
    @archived_groups = params[:archived_groups]

    Mobility.with_locale(@account.default_language_code) do
      mail(
        from: 'noreply@yunoo.io',
        to: @account.email_delivery,
        subject: I18n.t(
          'mailers.products.alert_products_with_archived_related_lms_objects.subject', locale: @account.default_language_code
        )
      )
    end
  end
end
