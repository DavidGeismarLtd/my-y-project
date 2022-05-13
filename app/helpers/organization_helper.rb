module OrganizationHelper
  def collaborators_for_session(session)
    @organization.collaborator_registrations_for(session).map do |registration|
      registration.user.full_name
    end.join(', ')
  end
end
