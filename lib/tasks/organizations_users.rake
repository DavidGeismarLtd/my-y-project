# frozen_string_literal: true

# TODO: add logs
namespace :organizations_users do
  desc 'create organization owner'
  task create_organizations_users_owner: :environment do
    OrganizationOwner.find_each do |organization_owner|
      if organization_owner.organization
        OrganizationsUser.create(
          organization: organization_owner.organization,
          user: organization_owner
        )
      end
    rescue ActiveRecord::RecordNotUnique => e
    end
  end
end
