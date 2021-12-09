module AppStylesHelper
  def logo(options = { raw_transformation: 'h_96' })
    if app_styles&.app_logo&.attached?
      cl_image_tag(app_styles.app_logo.key, options)
    else
      svg_logo('platform_logo_with_brand_name')
    end
  end

  def logo_footer
    if app_styles&.app_logo_footer&.attached?
      cl_image_tag(url_for(app_styles.app_logo_footer))
    else
      svg_logo('platform_logo_with_brand_name_white')
    end
  end
end
