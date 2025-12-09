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
      preferred_language
      lang
      automatic_deletion
      additional_information
      custom
      label
      lms_id
    ].freeze

    attr_accessor :organization, :raw_data, :account

    def initialize(organization, raw_data)
      self.organization = organization
      self.account = organization.account
      self.raw_data = raw_data.with_indifferent_access
      super()
    end

    def call
      ActsAsTenant.with_tenant(organization.account) do
        Rails.logger.info("Creating collaborator in organization #{organization.id}")
        create_collaborator!
        return unless account.lms_type_three_sixty_learning?

        update_collaborator_details_on_lms! if organization.create_collaborator_on_lms_from_import
      end
    end

    private

    def create_collaborator!
      if collaborator_in_organization?
        Rails.logger.info("Collaborator already in organization #{organization.id}")
        raise ExistingCollabatorError,
              "#{raw_data[:email]}, or lms_id: #{raw_data[:lms_id]} already present in #{organization.name}"
      end
      collaborator.skip_password_validation = true
      add_collaborator_to_organization!
    end

    def update_collaborator_details_on_lms!
      # custom fields
      return unless valid_custom_fields_lms_params.present? && account.lms_type == 'three_sixty_learning'

      create_user_custom_fields_on_lms
    end

    def add_collaborator_to_organization!
      # creating collaborator on lms
      # and in organization (extract to service)
      Rails.logger.info("collaborator : #{collaborator.inspect}")
      ActiveRecord::Base.transaction do
        OrganizationsUser.create!(
          organization:,
          user: collaborator,
          account: account
        )
        # if collaborator already exists on 360Learning we stop here
        next if collaborator.lms_id

        find_or_create_user_on_lms if organization.create_collaborator_on_lms_from_import
      end
    end

    def find_or_create_user_on_lms
      ::LearningManagementSystems::FindOrCreateUserService.call(user: collaborator, groups: all_groups || [])
    end

    def all_groups
      if authorized_params[:group_id] && organization.groups.present?
        return (organization.groups + [group_from_authorized_params]).uniq.compact
      end

      return [group_from_authorized_params] if authorized_params[:group_id].present?

      organization.groups
    end

    def group_from_authorized_params
      ThreeSixtyLearning::Group.find_by_lms_id(authorized_params[:group_id])
    end

    def create_user_custom_fields_on_lms
      case account.lms_type
      when 'three_sixty_learning'
        ::LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser.call(
          user: collaborator,
          attributes: {
            values: valid_custom_fields_lms_params
          }
        )
      when 'rise_up'
        ::LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser.call(
          user: collaborator,
          custom_fields: custom_fields_for_rise_up
        )
      end
    end

    def collaborator
      return @collaborator if @collaborator
      Rails.logger.info("Finding or creating collaborator for #{raw_data.inspect}")
      candidate_user = if raw_data['lms_id'].present?
          User.find_by(lms_id: raw_data['lms_id'])
        else
          User.find_by(email: raw_data['email'])
        end
      # log collaborator_params
      Rails.logger.info("Collaborator params: #{collaborator_params.inspect}")
      @collaborator ||= candidate_user || Collaborator.new(collaborator_params)
    end

    def collaborator_params
      {
        email: raw_data['email'],
        lms_email: raw_data['email'],
        first_name: raw_data['first_name'],
        last_name: raw_data['last_name'],
        username: raw_data['username'],
        preferred_language: raw_data['preferred_language'],
        lms_id: raw_data['lms_id'],
        account_id: organization.account.id,
        lms_data: raw_data
      }
    end

    def user_params_for_three_sixty_learning_find_or_create
      @user_params_on_lms = authorized_params
      # @user_params_on_lms = merge_label_in_authorized_params! if raw_data['label'].present?
      @user_params_on_lms
    end

    # def merge_label_in_authorized_params!
    #   @user_params_on_lms.merge!(
    #     labels: {
    #       '0' => authorized_params[:label]
    #     }
    #   )
    # end

    def authorized_params
      raw_data.slice(*AUTHORIZED_PARAMS_LIST)
    end

    def valid_custom_fields_lms_params
      custom_fields.map do |key, value|
        custom_field = ::ThreeSixtyLearning::CustomField.find_by(
          account_id: account.id,
          lms_name: key
        )
        next unless custom_field

        {
          'customFieldId' => custom_field.lms_id,
          'value' => value
        }
      end.compact
    end

    def custom_fields
      raw_data.except(*AUTHORIZED_PARAMS_LIST)
    end

    def collaborator_in_organization?
      scope = OrganizationsUser.joins(:user)
                              .where(organization_id: organization.id)

      if raw_data['lms_id'].present?
        scope.exists?(users: { lms_id: raw_data['lms_id'] })
      else
        scope.exists?(users: { email: raw_data['email'] })
      end
    end
  end
end
