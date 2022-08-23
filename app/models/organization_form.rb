# # frozen_string_literal
#

class OrganizationForm
  # see https://guides.rubyonrails.org/active_model_basics.html#attribute-methods
  include ActiveModel::Model
  attr_accessor :organization_owner

  OWNER_ATTRS = %i[
    email
    first_name
    last_name
    password
  ]

  ORGANIZATION_ATTRS = %i[
    name
    phone
    learners_count
  ]

  def initialize(params = {})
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
      create_organization_owner
    end
    errors.empty?
  rescue StandardError => e
    if e.respond_to?(:record)
      e.record.errors.each do |error|
        errors.add(error.attribute, error.type, error.options)
      end
    elsif e.is_a?(ActiveRecord::RecordNotUnique)
      errors.add(:email, :taken)
    else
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
      name: name,
      phone: phone,
      learners_count: learners_count
    }
  end

  def create_organization_owner
    if organization_owner.password.present?
      organization_owner.save!
    else
      organization_owner.skip_password_validation = true
      organization_owner.invite!
    end
    # remove self referential
    self.organization_owner = organization_owner
    organization.update!(
      organization_owner_id: organization_owner.id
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
      first_name: first_name,
      last_name: last_name,
      email: email,
      password: password
    }
  end
end
# # handles creation of a new organization
# # and invitation of organization owner
# # check with Ben for translations
# class OrganizationForm
#   include ActiveModel::Model
#
#   attr_accessor(
#     :name,
#     :phone,
#     :organization_owner_email,
#     :organization_owner_first_name,
#     :organization_owner_last_name,
#     :learners_count
#   )
#
#   def save
#     ActiveRecord::Base.transaction do
#       create_organization
#       create_organization_owner
#     end
#   rescue Exception => e
#     # NOTE : NOTHING TO DO
#   ensure
#     errors.blank?
#   end
#
#   def organization
#     @organization ||= Organization.new(organization_params)
#   end
#
#   protected
#
# def create_organization
#   organization.save!
# rescue ActiveRecord::RecordInvalid
#   errors.add(
#     :organization,
#     organization.errors.full_messages.join(', ')
#   )
# end
#
# def create_organization_owner
#   organization_owner.skip_password_validation = true
#   organization_owner.invite!
#   organization.update!(
#     organization_owner_id: organization_owner.id
#   )
# rescue ActiveRecord::RecordInvalid
#   handle_organization_owner_validation_errors
# rescue ActiveRecord::RecordNotUnique => e
#   handle_not_unique_email_error(e)
# end
#
#   def handle_not_unique_email_error(error)
#     raise error unless error.message.include?(
#       'index_users_on_email_and_account_id'
#     )
#
#     errors.add(
#       :organization_owner_email,
#       message: 'Cant create account with this email'
#     )
#   end
#
#   def handle_organization_owner_validation_errors
#     return unless organization_owner.errors.present?
#
#     organization_owner.errors.delete(:organization)
#     errors.add(
#       :organization_owner,
#       organization_owner.errors.full_messages.join(', ')
#     )
#   end
#
#   def organization_params
#     {
#       name: name,
#       phone: phone,
#       learners_count: learners_count
#     }
#   end
#
# def organization_owner
#   @organization_owner ||= OrganizationOwner.new(
#     organization_owner_params
#   )
# end
#
# def organization_owner_params
#   {
#     organization_id: organization&.id,
#     first_name: organization_owner_first_name,
#     last_name: organization_owner_last_name,
#     email: organization_owner_email
#   }
# end
# end
