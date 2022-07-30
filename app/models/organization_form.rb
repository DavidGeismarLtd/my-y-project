class OrganizationForm
  include ActiveModel::Model

  attr_accessor(
    :name,
    :phone,
    :organization_owner_email,
    :organization_owner_first_name,
    :organization_owner_last_name,
    :learners_count
  )

  # def initialize(*args)
  #   self.errors = []
  #   super()
  # end

  def save
    ActiveRecord::Base.transaction do
      create_organization
      create_organization_owner
      @organization.update!(
        organization_owner_id: @organization_owner.id
      )
    end
  end

  protected

  def create_organization
    @organization = Organization.new(
      name: name,
      phone: phone,
      learners_count: learners_count
    )
    @organization.save!
  rescue ActiveRecord::RecordInvalid => e
    errors.add(organization_errors: @organization.errors)
  end

  def create_organization_owner
    @organization_owner = OrganizationOwner.new(
      organization_id: @organization&.id,
      first_name: organization_owner_first_name,
      last_name: organization_owner_last_name,
      email: organization_owner_email
    )
    organization_owner.skip_password_validation = true
    @organization_owner.invite!
  rescue ActiveRecord::RecordInvalid => e
    user_errors = @user.errors
    if user_errors
      user_errors.delete(:organization)
      errors.add(user_errors: user_errors)
    end
  end
end
