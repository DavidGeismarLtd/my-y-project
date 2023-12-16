module OnboardingWizardHelper
  def should_render_onboarding_wizard?
    current_user&.admin?
  end

  def onboarding_steps
    I18n.t('tutorial_wizard.onboarding.steps').to_json.html_safe
  end
end
