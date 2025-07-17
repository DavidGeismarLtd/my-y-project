# app/form_builders/account_form_builder.rb
class AccountFormBuilder < ActionView::Helpers::FormBuilder
  # Override the default label helper
  #
  # - Tries account‑scoped translation first:
  #     scope: "#{account.name}.activemodel.attributes.#{model_name.i18n_key}"
  # - Falls back to the normal human attribute name
  def label(method, text = nil, **options, &block)
    account = @template.current_account
    if account
      i18n_key = :"activemodel.attributes.#{object.model_name.i18n_key}.#{method}"
      if I18n.exists?(i18n_key, scope: account.name)
        text = I18n.t(i18n_key, scope: account.name)
      end
    end

    super(method, text, **options, &block)
  end
end