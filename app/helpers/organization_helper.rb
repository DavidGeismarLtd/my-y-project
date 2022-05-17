module OrganizationHelper
  def popover_collaborator_list(session)
    collaborators = @organization.collaborator_registrations_for(session)
    if collaborators.present?
      collaborators.map do |registration|
        "<li style='color: white'>#{registration.user.full_name} - #{registration.user.email}</li>"
      end.join(', ')

    end
  end
end
