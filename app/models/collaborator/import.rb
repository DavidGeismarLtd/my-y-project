class Collaborator::Import
  class ExistingCollabatorError < StandardError; end
  AUTHORIZED_PARAMS_LIST = %i[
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
  ]

  include ActiveModel::Model
  attr_accessor :import_job_id

  def save
    process!
    errors.none?
  end

  def process!
    @imported_count = 0
    CSV.parse(csv_uri, headers: true, header_converters: :symbol, col_sep: ';') do |row|
      @row = row.to_h
      # deleting what we dont handle
      @row.except!(nil, :role)
      begin
        if collaborator_in_organization?
          raise ExistingCollabatorError,
                "#{row[:email]} already present in #{organization.name}"
        end

        @collaborator = Collaborator.find_by(email: @row[:email]) ||
                        Collaborator.new(collaborator_params)
        # creating collaborator on lms
        # and in organization (extract to service)
        ActiveRecord::Base.transaction do
          organization.collaborators << @collaborator
          # if collaborator already exists on 360Learning we stop here
          next if @collaborator.learning_360_id

          @collaborator.find_or_create_on_360(
            user_params_on_lms
          )
        end
        # setting automatic deletion
        update_automatic_deletion_on_lms if @row['automatic_deletion']
        # custom fields
        create_user_custom_fields_on_lms if valid_custom_fields.present?

        @imported_count += 1
      rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid, ExistingCollabatorError,
             Learning360::ApiResponseError => e
        handle_error(e)
      end
    end
  end

  def csv_uri
    URI.parse(import_job.csv_file.url).read
  end

  def import_job
    @import_job ||= ImportJob.find(import_job_id)
  end

  def update_automatic_deletion_on_lms
    @collaborator.update_on_lms(
      toDeactivateAt: Date.new(lms_data['automatic_deletion']).strftime('%Y-%m-%d')
    )
  end

  def create_user_custom_fields_on_lms
    valid_custom_fields.each do |custom_field_id, custom_field_value|
      @collaborator.add_custom_field_on_lms(
        value: custom_field_value,
        custom_field_id: custom_field_id
      )
    end
  end

  def collaborator_params
    {
      email: @row[:email],
      lms_email: @row[:email],
      password: @row[:password] || 'default_collaborator',
      first_name: @row[:first_name],
      last_name: @row[:last_name]
    }
  end

  def handle_error(error)
    case error.class.to_s
    when 'Collaborator::Import::ExistingCollabatorError'
      errors.add(:base, "Line #{$.} - #{error.message}")
    when 'Learning360::ApiResponseError'
      errors.add(:base, "Line #{$.} - #{error.message}")
    when 'ActiveRecord::RecordInvalid'
      errors.add(:base, "Line #{$.} - #{@collaborator.errors.full_messages.join(',')}")
    end
  end

  def collaborator_in_organization?
    OrganizationsUser
      .joins(:user)
      .where('user.email': @row[:email], organization_id: organization_id)
      .first
  end

  def user_params_on_lms
    return authorized_params

    if @row[:group_id].present?
      authorized_params.merge!(
        groups: {
          '0' => authorized_params[:group_id]
        }
      )
    end

    if @row[:label].present?
      authorized_params.merge!(
        labels: {
          '0' => authorized_params[:label]
        }
      )
    end
  end

  def authorized_params
    @row.slice(*AUTHORIZED_PARAMS_LIST)
  end

  def valid_custom_fields
    custom_fields.map do |key, value|
      custom_field = CustomField.where("lms_data -> 'name' ? :name", name: key).first
      return { custom_field._id => value } if custom_field
    end.compact
  end

  def custom_fields
    @row.except(*AUTHORIZED_PARAMS_LIST)
  end

  def organization
    @organization ||= Organization.find(organization_id)
  end
end
