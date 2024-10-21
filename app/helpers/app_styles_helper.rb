module AppStylesHelper
  def logo(options = { raw_transformation: 'h_96' })
    if current_tenant.app_style&.app_logo&.attached?
      cl_image_tag(current_tenant.app_style.app_logo.key, options)
    else
      svg_icon(name: 'logos_yunoo/logo-yunoo-66px', classes: options[:class] || 'hidden lg:block')
    end
  end

  def logo_mobile(options = {})
    if current_tenant.app_style&.logo_1x1&.attached?
      cl_image_tag(current_tenant.app_style.logo_1x1.key, options)
    elsif current_tenant.app_style&.app_logo&.attached?
      cl_image_tag(current_tenant.app_style.app_logo.key, options)
    else
      svg_icon(name: 'logos_yunoo/logo-yunoo-mobile', classes: options[:class] || 'block lg:hidden')
    end
  end

  def logo_footer(options = { raw_transformation: 'h_120' })
    if current_tenant.app_style&.app_logo_footer&.attached?
      cl_image_tag(current_tenant.app_style.app_logo_footer.key, options)
    else
      svg_icon(name: 'logos_yunoo/logo-yunoo-122px')
    end
  end
end
