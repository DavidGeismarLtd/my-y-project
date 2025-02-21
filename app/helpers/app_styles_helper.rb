module AppStylesHelper
  def logo(options = { raw_transformation: 'h_96' })
    if current_tenant.app_style&.app_logo&.attached?
      cl_image_tag(current_tenant.app_style.app_logo.key, options)
    else
      svg_icon(name: 'logos_monetisation/primary', classes: options[:class] || 'hidden lg:block')
    end
  end

  def logo_mobile(options = {})
    if current_tenant.app_style&.logo_1x1&.attached?
      cl_image_tag(current_tenant.app_style.logo_1x1.key, options)
    elsif current_tenant.app_style&.app_logo&.attached?
      cl_image_tag(current_tenant.app_style.app_logo.key, options)
    else
      svg_icon(name: 'logos_monetisation/primary', classes: options[:class] || 'block lg:hidden')
    end
  end

  def logo_footer(options = { raw_transformation: 'h_120' })
    if current_tenant.app_style&.app_logo_footer&.attached?
      cl_image_tag(current_tenant.app_style.app_logo_footer.key, options)
    else
      svg_icon(name: 'logos_monetisation/primary', classes: options[:class] || '')
    end
  end

  def app_styles_colors_items
    [
      {
        section: t('common.app_style.general'),
        items: ['base_text_color']
      },
      {
        section: t('common.app_style.buttons'),
        items: ['btn_primary_background_color', 'btn_primary_text_color', 'btn_secondary_background_color', 'btn_secondary_text_color', 'btn_tertiary_background_color', 'btn_tertiary_text_color']
      },
      {
        section: t('common.app_style.gradient_banner'),
        items: ['background_gradient_start', 'background_gradient_end', 'text_color_on_gradient']
      },
      {
        section: t('common.app_style.tags'),
        items: ['tag_background_color']
      }
    ]
  end
end
