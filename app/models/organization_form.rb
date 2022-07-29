class OrganizationForm
  include ActiveModel::API

  attr_accessor :name, :email, :message, :first_name, :last_name, :email
  attr_accessor :errors

  def save(params)
    ActiveRecord::Base.transaction do
      create_organization
      create_organization_owner
    end
  end

  protected

  def create_organization
    @organization = Organization.new(
      name: name,
      phone: phone,
      learner_count: learner_count
    )
    @organization.save!
  rescue Exception => e
    self.errors += @organization.errors
  end

  def create_organization_owner
    @user = OrganizationOwner.new(
      organization_id: @organization&.id,
      first_name: first_name,
      last_name: last_name,
      email: email
    )
    @user.save!
  rescue Exception => e
    user_errors = @user.errors
    if user_errors
      user_errors.delete(:organization)
      self.errors = += user_errors
    end
  end
end
