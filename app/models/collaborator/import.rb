require 'open-uri'

class Collaborator
  class Import
    include ActiveModel::Model
    attr_accessor :import_job_id, :organization_id

    def save
      process!
      errors.none?
    end

    def process!
      @imported_count = 0
      CSV.parse(csv_file, headers: true, header_converters: :symbol, col_sep: ';',
                          liberal_parsing: true) do |collaborator_data|
        add_collaborator_to_organization!(collaborator_data)
        @imported_count += 1
      rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid, Organizations::ExistingCollabatorError,
             Learning360::ApiResponseError => e
        handle_error(e)
      end
    end

    def add_collaborator_to_organization!(collaborator_data)
      Organizations::CreateCollaboratorService.call(
        organization,
        collaborator_data.to_h.except!(nil, :role)
      )
    end

    def csv_file
      # URI.open("/Users/davidgeismar/Downloads/employees_with_custom_fields_csv.csv")
      URI.open(import_job.csv_file.url)
    end

    def import_job
      @import_job ||= ImportJob.find(import_job_id)
    end

    def handle_error(error)
      case error.class.to_s
      when 'Organizations::ExistingCollabatorError'
        errors.add(:base, "Line #{$.} - #{error.message}")
      when 'Learning360::ApiResponseError'
        errors.add(:base, "Line #{$.} - #{error.message}")
      when 'ActiveRecord::RecordInvalid'
        errors.add(:base, "Line #{$.} - #{error.message}")
      end
    end

    def organization
      @organization ||= Organization.find(organization_id)
    end
  end
end
