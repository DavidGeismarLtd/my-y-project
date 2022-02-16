module GtmDatalayerHelper
  def should_render_datalayer_js
    Rails.env.production? && current_user&.customer? && (current_tenant.google_tag_manager_container_id.present? || current_tenant.yunoo_google_tag_manager_container_id.present?)
  end
end
