namespace :collaborators do
  desc 'collaborators'
  task create_collaborators_for_demo: :environment do
    demo = Account.find_by_name('Demo')
    10.times do |i|
      collaborator = Collaborator.create!(
        account_id: demo.id,
        organization_id: demo.organizations.first,
        first_name: FFaker::Name.first_name,
        last_name: FFaker::Name.last_name,
        password: 'random',
        email: "dageismar+collaborator#{i}@gmail.com",
        lms_email: "dageismar+collaborator#{i}@gmail.com"
      )
      OrganizationsUser.create!(
        organization_id: demo.organizations.first.id,
        user: collaborator
      )
    end
  end

  task reset_collaborators_with_password: :environment do
    Collaborator.where.not(encrypted_password: "").update_all(encrypted_password: "")
  end
end
