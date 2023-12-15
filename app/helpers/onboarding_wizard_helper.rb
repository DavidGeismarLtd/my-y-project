module OnboardingWizardHelper
  def should_render_onboarding_wizard?
    current_user&.admin?
  end

  def onboarding_translations
    I18n.t('onboarding_wizard.steps').to_json.html_safe
  end
end
