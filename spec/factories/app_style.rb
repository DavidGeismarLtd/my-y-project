FactoryBot.define do
  factory :app_style do
    association :account
    btn_primary_background_color { '#4437C8' }
    btn_primary_text_color { '#4437C8' }
    base_text_color { '#4437C8' }
    callback_modal_background { '#4437C8' }
    background_gradient_start { '#4437C8' }
    background_gradient_end { '#4437C8' }
    font_href { '#4437C8' }
    font_css_rule { '#4437C8' }
    btn_secondary_background_color { '#4437C8' }
    btn_secondary_text_color { '#4437C8' }
    btn_tertiary_background_color { '#4437C8' }
    btn_tertiary_text_color { '#4437C8' }
    text_color_on_gradient { '#4437C8' }
  end
end
