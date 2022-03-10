module GtmDatalayerHelper
  def should_render_datalayer_js
    (Rails.env.production? || is_staging_demo_account?) && current_user&.customer? && (current_tenant.google_tag_manager_container_id.present? || current_tenant.yunoo_google_tag_manager_container_id.present?)
  end

  def is_staging_demo_account?
    Rails.env.staging? && current_tenant.subdomain == 'demo'
  end
end
