# # frozen_string_literal
#

class OrganizationForm
  # see https://guides.rubyonrails.org/active_model_basics.html#attribute-methods
  include ActiveModel::Model
  attr_accessor :organization_owner, :form_type

  OWNER_ATTRS = %i[
    email
    first_name
    last_name
    password
  ]

  ORGANIZATION_ATTRS = %i[
    email
    name
    phone
    learners_count
    catalog
    catalog_id
  ]




  # allow form builder & controller to work with nested attributes transparently
  def custom_field_values
    organization.custom_field_values
  end

  def custom_field_values_attributes=(attrs)
    organization.assign_attributes(custom_field_values_attributes: attrs)
  end
 
  #'create_organization_owner'
  # When initializing, determine the form type based on the email presence
  # unless a form_type is already provided.
  def initialize(params = {}, form_type = nil)
    # If no form type is provided, use 'invite_organization_owner' when an email is given,
    # or 'without_owner' when it is not.

     # Let ActiveModel::Model assign params to any available writers,
    # which includes `custom_field_values_attributes=`
    super(params)
    self.form_type = form_type || (params[:email].present? ? 'invite_organization_owner' : 'without_owner')
    (OWNER_ATTRS + ORGANIZATION_ATTRS).each do |key|
      send("#{key}=", params[key])
    end
  end

  (OWNER_ATTRS + ORGANIZATION_ATTRS).each do |key|
    attr_accessor key
  end

  def save
    # FIXME
    # RESET_ERROR
    ActiveRecord::Base.transaction do
      create_organization
      create_organization_owner if create_owner?
      create_billing_detail
    end
    errors.empty?
  rescue StandardError => e
    if e.respond_to?(:record)
      e.record.errors.each do |error|
        errors.add(error.attribute, error.type)
      end
    elsif e.is_a?(ActiveRecord::RecordNotUnique)
      errors.add(:email, :taken)
    else
      Rails.logger.error(e)
      errors.add(:base, 'Cannot save')
    end
    errors.empty?
    # FIXME: dchange Exception for specific Transaction error
    # NOTE: Silent transaction error
    # ensure
  end

  def create_organization
    organization.save!
  end

  def organization
    @organization ||= Organization.new(organization_params)
  end

  def organization_params
    {
      email:,
      name:,
      phone:,
      learners_count:,
      catalog_id:
    }
  end

  def create_organization_owner
    create_or_invite_organization_owner
    create_organization_user
    self.organization_owner = organization_owner
  end

  def create_or_invite_organization_owner
    if form_type == 'invite_organization_owner'
      organization_owner.skip_password_validation = true
      organization_owner.invite!
    else
      organization_owner.save!
    end
  end

  def create_organization_user
    OrganizationsUser.create!(
      organization:,
      user: organization_owner
    )
  end

  def create_billing_detail
    BillingDetail.create!(
      billable_kind: 'company',
      billable: organization,
      account: organization.account,
      name: organization.name,
      company_name: organization.name,
      contact_first_name: organization_owner.first_name,
      contact_last_name: organization_owner.last_name,
      contact_email: if organization.email.present?
                       organization.email
                     elsif organization_owner.email.present?
                       organization_owner.email
                     end
    )
  end

  def organization_owner
    @organization_owner ||= OrganizationOwner.new(
      organization_owner_params
    )
  end

  def organization_owner_params
    {
      organization_id: organization&.id,
      first_name:,
      last_name:,
      email:,
      password:,
      username: email
    }
  end


  private

  def create_owner?
    form_type != 'without_owner'
  end
end
