module GtmDatalayerHelper
  def should_render_datalayer_js
    return true
    (Rails.env.production? || is_staging_demo_account?) &&
      (current_tenant.google_tag_manager_container_id.present? ||

        current_tenant.yunoo_google_tag_manager_container_id.present?)
  end

  def datalayer_actions_with_user_id
    return session[:datalayer_actions]
    session[:datalayer_actions].map do |datalayer_action|
      datalayer_action.merge({ user_id: current_user&.id })
    end
  end

  def should_render_yunoo_gtm_script
    (Rails.env.production? || is_staging_demo_account?) &&
      current_tenant.yunoo_google_tag_manager_container_id.present? &&
      performance_cookies_accepted?
  end

  def should_render_tenant_gtm_script
    Rails.env.production? && current_tenant.google_tag_manager_container_id.present?
  end

  def is_staging_demo_account?
    Rails.env.staging? && current_tenant.subdomain == 'demo'
  end

  def purchase_value_gtm
    return @payment_transaction.stripe_checkout_session['amount_total'] / 100.0 if @payment_transaction

    0
  end

  def purchase_tax_gtm
    return @payment_transaction.stripe_checkout_session['total_details']['amount_tax'] / 100.0 if @payment_transaction

    0
  end

  def purchase_currency_gtm
    return @payment_transaction.stripe_checkout_session['currency'].upcase if @payment_transaction

    ''
  end

  def purchase_coupon_gtm
    if @payment_transaction
      @payment_transaction.stripe_checkout_session['line_items']['data'].map do |line_item|
        line_item['discounts'].map do |discount|
          discount['discount']['coupon']['id']
        end.uniq.join(', ')
      end.uniq.join(', ')
    end
  end

  def transaction_id_gtm
    return params[:checkout_session_id] if params[:checkout_session_id]

    "free-#{@registration.id}" if @free_product
  end
end
