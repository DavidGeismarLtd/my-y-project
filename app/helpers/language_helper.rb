module LanguageHelper
  def same_lang_as_default?(lang_code)
    lang_code.to_s == ActsAsTenant.current_tenant.default_language_code.downcase.to_s
  end
end
