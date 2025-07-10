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
    @problematic_products = params[:problematic_products]
    @account = params[:account]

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
