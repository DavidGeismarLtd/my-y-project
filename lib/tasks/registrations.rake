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

  task set_creation_date: :environment do
    Registration.where(created_at: nil).update_all(
      created_at: DateTime.new(2001,2,3)
    )
  end

  desc 'update learning_items'
  task update_learning_items: :environment do
    Registration.find_each do |registration|
      if registration.learning_item_type
        registration.learning_item_type = "ThreeSixtyLearning::#{registration.learning_item_type}"
        registration.save(validate: false)
      end
    end
  end
end
