module OrganizationHelper
  def organization_path_header
    return organizations_path if current_user.organizations.count > 1

    organization_path(current_user.organizations.first)
  end

  def popover_collaborator_list(session)
    collaborators = @organization.collaborator_registrations_for(session)
    if collaborators.present?
      collaborators.map do |registration|
        "<li style='color: white'>#{registration.user.full_name} - #{registration.user.email}</li>"
      end.join(', ')

    end
  end
end
