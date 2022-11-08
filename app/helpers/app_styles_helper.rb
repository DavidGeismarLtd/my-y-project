module AppStylesHelper
  def logo(options = { raw_transformation: 'h_96' })
    if current_tenant.app_style&.app_logo&.attached?
      cl_image_tag(current_tenant.app_style.app_logo.key, options)
    else
      svg_logo('platform_logo_with_brand_name')
    end
  end

  def logo_footer(options = { raw_transformation: 'h_120' })
    if current_tenant.app_style&.app_logo_footer&.attached?
      cl_image_tag(current_tenant.app_style.app_logo_footer.key, options)
    else
      svg_logo('platform_logo_with_brand_name_white')
    end
  end
end
