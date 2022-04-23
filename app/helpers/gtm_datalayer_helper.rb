module GtmDatalayerHelper
  def should_render_datalayer_js
    (Rails.env.production? || is_staging_demo_account?) &&
      (current_tenant.google_tag_manager_container_id.present? ||

        current_tenant.yunoo_google_tag_manager_container_id.present?)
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

  def transaction_id_gtm
    return params[:checkout_session_id] if params[:checkout_session_id]

    "free-#{@registration.id}" if @free_product
  end
end
