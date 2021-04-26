FactoryBot.define do
  factory :global_config do
    association :account
    brand_color { 'premium' }
    background_gradient_start { 'premium' }
    background_gradient_end { 'premium' }
    stripe_account { 'premium' }
    stripe_account_link { 'premium' }
    btn_background_color { 'premium' }
    btn_text_color { 'premium' }
    base_text_color { 'premium' }
    font_href { 'premium' }
    font_css_rule { 'premium' }
  end
end
