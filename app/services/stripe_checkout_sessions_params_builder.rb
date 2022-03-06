class StripeCheckoutSessionParamsBuilder


  def base_stripe_params
    {
      billing_address_collection: 'required',
      payment_method_types: %w[card sepa_debit],
      line_items: stripe_line_items,
      mode: stripe_checkout_mode,
      success_url: success_url_with_default,
      cancel_url: cancel_url_with_default,
      locale: I18n.locale.to_s,
      metadata: stripe_metadata,
      allow_promotion_codes: true,
      tax_id_collection: {
        enabled: true
      }
    }
  end

  def subscription_params
    {
      subscription_data: {
        application_fee_percent: 3.5
      }
    }
  end
end
