module ToursHelper
  def should_render_onboarding_tour?
    current_user&.admin? && !current_user.onboarding_tour_completed
  end

  def should_render_onboarding_organization_owner_tour?
    current_user&.organization_owner? && !current_user.onboarding_tour_completed
  end

  def render_tour(tour_name)
    render 'tours/tour_info_box', tour_config: tour_config(tour_name), start_step: tour_starting_step(tour_name)
  end

  def tour_starting_step(tour_name)
    if current_user.respond_to?("#{tour_name}_tour_current_step")
      current_user.send("#{tour_name}_tour_current_step")
    else
      0
    end
  end

  def tour_config(tour_name)
    # Path to the tours.yml file
    tours_file_path = Rails.root.join('config', 'tours.yml')

    # Load the YAML file
    tours_config = YAML.load_file(tours_file_path)

    # Extract the onboarding steps
    config = tours_config['tours'][tour_name]

    # Convert to JSON and mark as HTML safe
    config.to_json.html_safe
  end
end
