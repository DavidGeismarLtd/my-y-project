module ToursHelper
  def should_render_onboarding_tour?
    current_user&.admin? && !current_user.onboarding_tutorial_completed
  end

  def onboarding_tour_config
    # Path to the tours.yml file
    tours_file_path = Rails.root.join('config', 'tours.yml')

    # Load the YAML file
    tours_config = YAML.load_file(tours_file_path)

    # Extract the onboarding steps
    onboarding_config = tours_config['tours']['onboarding']

    # Convert to JSON and mark as HTML safe
    onboarding_config.to_json.html_safe
  end
end
