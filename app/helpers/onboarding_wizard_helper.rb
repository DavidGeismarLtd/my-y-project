module OnboardingWizardHelper
  def should_render_onboarding_wizard?
    current_user&.admin?
  end
end
