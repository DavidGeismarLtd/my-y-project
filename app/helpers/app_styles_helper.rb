module AppStylesHelper
  def logo(options = { raw_transformation: 'h_96' })
    if current_tenant.app_style&.app_logo&.attached?
      cl_image_tag(current_tenant.app_style.app_logo.key, options)
    else
      cl_image_tag('logo_yunoo_orange_kkpo8a', options)
    end
  end

  def logo_mobile(options = {})
    if current_tenant.app_style&.logo_1x1&.attached?
      cl_image_tag(current_tenant.app_style.logo_1x1.key, options)
    elsif current_tenant.app_style&.app_logo&.attached?
      cl_image_tag(current_tenant.app_style.app_logo.key, options)
    else
      cl_image_tag('logo_yunoo_orange_kkpo8a', options)
    end
  end

  def logo_footer(options = { raw_transformation: 'h_120' })
    if current_tenant.app_style&.app_logo_footer&.attached?
      cl_image_tag(current_tenant.app_style.app_logo_footer.key, options)
    else
      cl_image_tag('logo_yunoo_blanc_iiqq6c', options)
    end
  end
end
