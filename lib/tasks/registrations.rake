namespace :registrations do
  desc 'collaborators'
  task add_organization: :environment do
    Collaborator.find_each do |collaborator|
      next if collaborator.organizations.count > 1
      
      organization = collaborator.organizations.first
      collaborator.registrations.update_all(
        organization_id: organization.id
      )
    end
  end
end
