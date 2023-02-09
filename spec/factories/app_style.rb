FactoryBot.define do
  factory :app_style do
    association :account
    btn_primary_background_color { '#4437C8' }
    btn_primary_text_color { '#FFFAFC' }
    base_text_color { '#140027' }
    callback_modal_background { '#0575e6' }
    background_gradient_start { '#0575E6' }
    background_gradient_end { '#021B79' }
    font_href { 'https://fonts.googleapis.com/css2?family=Raleway:wght@200;300;400;500;700;800;900&display=swap' }
    font_css_rule { "'Raleway', sans-serif" }
    btn_secondary_background_color { '#140027' }
    btn_secondary_text_color { '#FFFAFC' }
    btn_tertiary_background_color { '#E61C1A' }
    btn_tertiary_text_color { '#E61C1A' }
    text_color_on_gradient { '#FFFAFC' }
  end
end
