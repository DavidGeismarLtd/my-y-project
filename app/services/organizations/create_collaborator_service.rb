module Organizations
  class ExistingCollabatorError < StandardError; end

  class CreateCollaboratorService < ApplicationService
    AUTHORIZED_PARAMS_LIST = %w[
      account_id
      email
      mail
      group_id
      phone
      groups
      last_name
      lastName
      first_name
      firstName
      sendCredentials
      organization
      title
      job
      password
      language
      lang
      automatic_deletion
      additional_information
      custom
      label
    ].freeze

    attr_accessor :organization, :raw_data

    def initialize(organization, raw_data)
      self.organization = organization
      self.raw_data = raw_data
      super()
    end

    def call
      create_collaborator!
      update_collaborator_details_on_lms! if organization.create_collaborator_on_lms_from_import
    end

    private

    def create_collaborator!
      if collaborator_in_organization?

        raise ExistingCollabatorError,
              "#{raw_data[:email]} already present in #{organization.name}"
      end
      collaborator.skip_password_validation = true
      add_collaborator_to_organization!
    end

    def update_collaborator_details_on_lms!
      # setting automatic deletion
      update_automatic_deletion_on_lms if raw_data['automatic_deletion']
      # custom fields
      create_user_custom_fields_on_lms if valid_custom_fields.present?
    end

    def add_collaborator_to_organization!
      # creating collaborator on lms
      # and in organization (extract to service)
      ActiveRecord::Base.transaction do
        organization.collaborators << collaborator
        # if collaborator already exists on 360Learning we stop here
        next if collaborator.learning_360_id

        if organization.create_collaborator_on_lms_from_import
          collaborator.find_or_create_on_360(
            user_params_on_lms
          )
        end
      end
    end

    def update_automatic_deletion_on_lms
      collaborator.update_on_lms(
        toDeactivateAt: Date.new(
          lms_data['automatic_deletion']
        ).strftime('%Y-%m-%d')
      )
    end

    def create_user_custom_fields_on_lms
      # revoir + create custom_fields locally
      valid_custom_fields.each do |custom_field_id, custom_field_value|
        collaborator.add_custom_field_on_lms(
          value: custom_field_value,
          custom_field_id: custom_field_id
        )
      end
    end

    def collaborator
      @collaborator ||= Collaborator.find_by(email: raw_data['email']) ||
                        Collaborator.new(collaborator_params)
    end

    def collaborator_params
      {
        email: raw_data['email'],
        lms_email: raw_data['email'],
        first_name: raw_data['first_name'],
        last_name: raw_data['last_name'],
        account_id: organization.account.id
      }
    end

    def user_params_on_lms
      merge_group_id_in_authorized_params! if raw_data['group_id'].present?
      merge_label_in_authorized_params! if raw_data['label'].present?
      authorized_params
    end

    def merge_label_in_authorized_params!
      authorized_params.merge!(
        labels: {
          '0' => authorized_params[:label]
        }
      )
    end

    def merge_group_id_in_authorized_params!
      authorized_params.merge!(
        groups: {
          '0' => authorized_params[:group_id]
        }
      )
    end

    def authorized_params
      raw_data.slice(*AUTHORIZED_PARAMS_LIST)
    end

    def valid_custom_fields
      custom_fields.map do |key, value|
        custom_field = CustomField.find_by(
          name: key
        )
        return { custom_field.lms_id => value } if custom_field
      end.compact
    end

    def custom_fields
      raw_data.except(*AUTHORIZED_PARAMS_LIST)
    end

    def collaborator_in_organization?
      OrganizationsUser
        .joins(:user)
        .where(
          'user.email': raw_data['email'], organization_id: organization.id
        ).first
    end
  end
end
