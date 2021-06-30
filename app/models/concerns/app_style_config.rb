module AppStyleConfig
  extend ActiveSupport::Concern
  BASE_STYLES = {
    btn_primary_background_color: '#4437C8',
    btn_primary_text_color: '#FFFAFC',
    btn_secondary_background_color: '#140027',
    btn_secondary_text_color: '#FFFAFC',
    btn_tertiary_background_color: '#FFFAFC',
    btn_tertiary_text_color: '#140027',
    callback_modal_background: '#0575e6',
    base_text_color: '#140027',
    text_color_on_gradient: '#FFFAFC',
    background_gradient_start: '#0575E6',
    background_gradient_end: '#021B79'
  }.freeze

  BASE_STYLES.each do |base_style_attribute, base_style_value|
    define_method("#{base_style_attribute}_with_default") do
      return send(base_style_attribute) if send(base_style_attribute).present?

      base_style_value
    end

    define_method("#{base_style_attribute}_default") do
      base_style_value
    end
  end
end
