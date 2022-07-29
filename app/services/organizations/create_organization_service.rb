module Organizations
  class CreateOrganizationService < ApplicationService
    attr_accessor :organization, :organization_owner

    def initialize(organization:, organization_owner:)
      self.organization = organization
      self.organization_owner = organization_owner
      super()
    end

    def call
      ActiveRecord::Base.transaction do
        organization.save!
        organization_owner.organization_id = organization.id
        organization_owner.skip_password_validation = true
        organization_owner.invite!
        organization.update!(
          organization_owner_id: @organization_owner.id
        )
      end
    end
  end
end
