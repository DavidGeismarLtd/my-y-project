# frozen_string_literal

# handles creation of a new organization
# and invitation of organization owner
# check with Ben for translations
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

  def save
    ActiveRecord::Base.transaction do
      create_organization
      create_organization_owner
    end
    errors.blank?
  end

  def organization
    @organization ||= Organization.new(organization_params)
  end

  protected

  def create_organization
    organization.save!
  rescue ActiveRecord::RecordInvalid
    errors.add(
      :organization,
      organization.errors.full_messages.join(', ')
    )
  end

  def create_organization_owner
    organization_owner.skip_password_validation = true
    organization_owner.invite!
    organization.update!(
      organization_owner_id: organization_owner.id
    )
  rescue ActiveRecord::RecordInvalid
    handle_organization_owner_validation_errors
  rescue ActiveRecord::RecordNotUnique => e
    handle_not_unique_email_error(e)
  end

  def handle_not_unique_email_error(error)
    raise error unless error.message.include?(
      'index_users_on_email_and_account_id'
    )

    errors.add(
      :organization_owner_email,
      message: 'Cant create account with this email'
    )
  end

  def handle_organization_owner_validation_errors
    return unless organization_owner.errors.present?

    organization_owner.errors.delete(:organization)
    errors.add(
      :organization_owner,
      organization_owner.errors.full_messages.join(', ')
    )
  end

  def organization_params
    {
      name: name,
      phone: phone,
      learners_count: learners_count
    }
  end

  def organization_owner
    @organization_owner ||= OrganizationOwner.new(
      organization_owner_params
    )
  end

  def organization_owner_params
    {
      organization_id: organization&.id,
      first_name: organization_owner_first_name,
      last_name: organization_owner_last_name,
      email: organization_owner_email
    }
  end
end
