require 'open-uri'

class Collaborator
  class Import
    HANDLED_ERRORS = %w[
      Organizations::ExistingCollabatorError
      Learning360::ApiResponseError
      ActiveRecord::RecordInvalid
    ].freeze

    include ActiveModel::Model
    attr_accessor :import_job_id, :organization_id

    def save
      process!
      return unless errors.present?

      ::Organizations::ImportCollaboratorsMailer.with(
        organization_owner: organization.organization_owner,
        errors:
      ).errors.deliver
    end

    def process!
      @imported_count = 0
      CSV.parse(csv_file, headers: true, col_sep: ';',
                          liberal_parsing: true).each.with_index(1) do |collaborator_data, line_number|
        add_collaborator_to_organization!(collaborator_data)
        @imported_count += 1
      rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid, Organizations::ExistingCollabatorError,
             Learning360::ApiResponseError => e
        puts "Line Collaborator Import - error on line #{line_number} - #{e.message}"
        handle_error(e, line_number)
      end
    end

    def add_collaborator_to_organization!(collaborator_data)
      Rails.logger.info "Adding collaborator to organization: #{collaborator_data.inspect}"
      Organizations::CreateCollaboratorService.call(
        organization,
        collaborator_data.to_h.except!(nil, :role)
      )
    end

    def csv_file
      # create data sample
      # keep searching
      # file = URI.open('/Users/davidgeismar/Downloads/combat_str_without_send_cred_with_custom_fields_new_test_csv.csv')
      file = URI.open(import_job.csv_file.url)
      # removes BOM from excel file
      # https://stackoverflow.com/questions/5011504/is-there-a-way-to-remove-the-bom-from-a-utf-8-encoded-file
      # try 'bom|utf-8'
      content = file.read.force_encoding('UTF-8')
      content.gsub!("\xEF\xBB\xBF".force_encoding('UTF-8'), '')
      content
    end

    def handle_error(error, line_number)
      if HANDLED_ERRORS.include?(error.class.to_s)
        errors.add(:base, "Line Collaborator Import - error on line #{line_number} - #{error.message}")
      else
        Sentry.capture_message "Collaborator Import Error #{import_job.csv_file.url} - error on line #{line_number} - #{error.message}"
        Sentry.capture_exception(error)
      end
    end

    def import_job
      @import_job ||= ImportJob.find(import_job_id)
    end

    def organization
      @organization ||= Organization.find(organization_id)
    end
  end
end
