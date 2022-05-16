module OrganizationHelper
  def popover_collaborator_list(session)
    collaborators = @organization.collaborator_registrations_for(session)
    if collaborators.present?
      names = collaborators.map do |registration|
        registration.user.full_name
      end.join(', ')

      "data-tippy-content=#{names}"
    end
  end
end
