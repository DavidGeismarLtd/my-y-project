class BaseComponentPreview < ViewComponent::Preview
  %i[fr en pl it es de].each do |lang|
    define_method("with_locale_#{lang}") do
      I18n.locale = lang
      render_base_version
    end
  end
end
